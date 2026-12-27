import type { AsyncStorage } from "@react-native-async-storage/async-storage";
import { validateStorageName } from "../validateStorageName";

const databases = new Map<string | symbol, Map<string, string>>();
const instances = new Map<string, AsyncStorage>();

class AsyncStorageMemoryImpl implements AsyncStorage {
  constructor(private readonly name: string | symbol) {}

  private get store(): Map<string, string> {
    let store = databases.get(this.name);
    if (!store) {
      store = new Map();
      databases.set(this.name, store);
    }
    return store;
  }

  getItem = async (key: string): Promise<string | null> => {
    return this.store.get(key) ?? null;
  };

  setItem = async (key: string, value: string): Promise<void> => {
    this.store.set(key, value);
  };

  removeItem = async (key: string): Promise<void> => {
    this.store.delete(key);
  };

  getMany = async (keys: string[]): Promise<Record<string, string | null>> => {
    const store = this.store;
    return keys.reduce<Record<string, string | null>>((result, key) => {
      result[key] = store.get(key) ?? null;
      return result;
    }, {});
  };

  setMany = async (entries: Record<string, string>): Promise<void> => {
    const store = this.store;
    for (const [key, value] of Object.entries(entries)) {
      store.set(key, value);
    }
  };

  removeMany = async (keys: string[]): Promise<void> => {
    const store = this.store;
    for (const key of keys) {
      store.delete(key);
    }
  };

  getAllKeys = async (): Promise<string[]> => {
    return Array.from(this.store.keys());
  };

  clear = async (): Promise<void> => {
    this.store.clear();
  };
}

export function createAsyncStorage(databaseName: string): AsyncStorage {
  if (!instances.has(databaseName)) {
    instances.set(databaseName, new AsyncStorageMemoryImpl(databaseName));
  }
  return instances.get(databaseName)!;
}

export async function asyncStorageExists(
  databaseName: string
): Promise<boolean> {
  validateStorageName(databaseName);
  return databases.has(databaseName);
}

export async function deleteAsyncStorage(databaseName: string): Promise<void> {
  validateStorageName(databaseName);
  instances.delete(databaseName);
  databases.delete(databaseName);
}

export function clearAllMockStorages(): void {
  instances.clear();
  databases.clear();
}

const legacyStorage = new AsyncStorageMemoryImpl(Symbol("legacy"));
export default legacyStorage;
