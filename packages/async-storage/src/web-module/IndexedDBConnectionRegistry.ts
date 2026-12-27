import type { DBSchema, IDBPDatabase } from "idb";
import { deleteDB, openDB } from "idb";
import { AsyncStorageError } from "../AsyncStorageError";

const WebStorageTableName = "entries" as const;

export interface AsyncStorageWeb extends DBSchema {
  [WebStorageTableName]: {
    key: string;
    value: string | null;
  };
}

/**
 * Registry to keep one IndexedDB connection per database name.
 */
class IndexedDBConnectionRegistry {
  private registry: Map<string, Promise<IDBPDatabase<AsyncStorageWeb>>> =
    new Map();
  private deletions = new Map<string, Promise<void>>();

  public TableName = WebStorageTableName;

  public async exists(dbName: string): Promise<boolean> {
    // A snapshot must remain available even while another tab is blocking deletion.
    if (typeof indexedDB.databases !== "function") {
      throw AsyncStorageError.jsError(
        "This browser cannot list IndexedDB databases.",
        AsyncStorageError.Type.WebStorageError
      );
    }
    const databases = await indexedDB.databases();
    return databases.some(({ name }) => name === dbName);
  }

  public delete(dbName: string): Promise<void> {
    const pending = this.deletions.get(dbName);
    if (pending) {
      return pending;
    }
    const deletion = this.deleteDatabase(dbName).finally(() => {
      this.deletions.delete(dbName);
    });
    this.deletions.set(dbName, deletion);
    return deletion;
  }

  private async openExisting(dbName: string) {
    if (
      typeof indexedDB.databases === "function" &&
      !(await this.exists(dbName))
    ) {
      return undefined;
    }
    // A different tab may have deleted the database since enumeration.
    // Aborting creation also handles browsers that cannot list databases.
    let missing = false;
    try {
      return await openDB<AsyncStorageWeb>(dbName, undefined, {
        upgrade: (_, __, ___, tx) => {
          missing = true;
          // idb also rejects the transaction promise on an intentional abort.
          void tx.done.catch(() => undefined);
          tx.abort();
        },
      });
    } catch (e) {
      if (!missing) throw e;
      return undefined;
    }
  }

  private async deleteDatabase(dbName: string): Promise<void> {
    const db = await (this.registry.get(dbName) ?? this.openExisting(dbName));
    if (!db) return;
    this.registry.delete(dbName);
    try {
      if (!(await this.matchesSchema(db))) {
        throw AsyncStorageError.jsError(
          "The database does not match the AsyncStorage schema.",
          AsyncStorageError.Type.WebStorageError
        );
      }
    } finally {
      db.close();
    }
    await deleteDB(dbName, {
      blocked() {
        // IndexedDB cannot cancel a queued delete. Keep waiting for the actual result.
        // eslint-disable-next-line no-console
        console.warn(
          "[AsyncStorage] Database deletion is waiting for other connections. Close other tabs using this database."
        );
      },
    });
  }

  // Other libraries on this origin may also use an object store named "entries".
  private async matchesSchema(
    db: IDBPDatabase<AsyncStorageWeb>
  ): Promise<boolean> {
    if (
      db.version !== 1 ||
      db.objectStoreNames.length !== 1 ||
      !db.objectStoreNames.contains(WebStorageTableName)
    ) {
      return false;
    }
    const tx = db.transaction(WebStorageTableName, "readonly");
    const { keyPath, autoIncrement, indexNames } = tx.store;
    await tx.done;
    return keyPath === null && !autoIncrement && indexNames.length === 0;
  }

  public getOrCreate(dbName: string): Promise<IDBPDatabase<AsyncStorageWeb>> {
    const pending = this.deletions.get(dbName);
    if (pending) {
      return pending.then(() => this.getOrCreate(dbName));
    }
    if (this.registry.has(dbName)) {
      return this.registry.get(dbName)!;
    }
    const db = openDB<AsyncStorageWeb>(dbName, 1, {
      upgrade: (db) => {
        if (!db.objectStoreNames.contains(WebStorageTableName)) {
          db.createObjectStore(WebStorageTableName);
        }
      },
      blocked: (
        currentVersion: number,
        blockedVersion: number | null,
        _: IDBVersionChangeEvent
      ) => {
        throw AsyncStorageError.jsError(
          `New version (${blockedVersion}) is blocked by current one (${currentVersion})`,
          AsyncStorageError.Type.WebStorageError
        );
      },
      blocking: () => {
        // Release this tab's connection when another tab deletes the database.
        if (this.registry.get(dbName) === db) this.registry.delete(dbName);
        void db.then((connection) => connection.close());
      },
    });

    this.registry.set(dbName, db);

    // in case of error while opening, clear the storage to retry
    void db.catch(() => {
      if (this.registry.get(dbName) === db) this.registry.delete(dbName);
    });

    return db;
  }
}

export default new IndexedDBConnectionRegistry();
