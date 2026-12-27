import {
  deleteStorage,
  getLegacyStorage,
  storageExists,
} from "./createAsyncStorage";
import { validateStorageName } from "./validateStorageName";

export type { AsyncStorage } from "./AsyncStorage";
export { createAsyncStorage } from "./createAsyncStorage";

export { AsyncStorageError } from "./AsyncStorageError";

/** Checks for a persisted scoped database without creating it. */
export async function asyncStorageExists(
  databaseName: string
): Promise<boolean> {
  validateStorageName(databaseName);
  return storageExists(databaseName);
}

/** Removes a scoped database. Stop using it and await pending operations first. */
export async function deleteAsyncStorage(databaseName: string): Promise<void> {
  validateStorageName(databaseName);
  return deleteStorage(databaseName);
}

// Legacy storage that is proxy to an old storage data.
export default getLegacyStorage();
