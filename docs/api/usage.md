---
title: Usage
---

# Using Async Storage

The [
`AsyncStorage`](https://github.com/react-native-async-storage/async-storage/blob/main/packages/async-storage/src/AsyncStorage.ts)
interface provides a promise-based API for persistent key-value storage.
It mirrors the Web Storage API, with additional support for batch operations.

**Note:** AsyncStorage only stores strings. To save objects, arrays, or other non-string values, serialize them with
`JSON.stringify` before storing, and use `JSON.parse` when reading them back.

## Scoped storage

Each storage instance has its own isolated data, independent of other instances, based on the name you give it. This is known as **scoped storage**.

!!! warning "Windows and visionOS support"

    Windows and visionOS do not support scoped storages. It falls back to the previous v2 implementation, which provides a single storage per application.

## Creating a storage

Create a new storage instance by calling `createAsyncStorage` with a unique database name:

!!! note "Naming"

    Avoid including file extensions in the database name (like "user.db"). See [Database naming](db-naming.md) for details.

```typescript
import { createAsyncStorage } from "@react-native-async-storage/async-storage";

const userStorage = createAsyncStorage("john");
```

## Using a storage

After creating a storage instance, the storage is ready to use.

### Single item operations

You can store, retrieve, and remove individual keys using `setItem`, `getItem`, and `removeItem`.

Note that:

- `setItem` overwrites the current value if the key already exists.
- `removeItem` does nothing if the key does not exist; it does not throw an error.

```typescript
await userStorage.setItem("username", "doe_john");
// previously stored value is overridden
await userStorage.setItem("username", "john_doe");

let username = await userStorage.getItem("username");
console.log(username); // "john_doe"

await userStorage.removeItem("username");
// does nothing, item is already removed
await userStorage.removeItem("username");

username = await userStorage.getItem("username");
console.log(username); // null
```

### Batch operations

Use batch methods to handle multiple keys at once. These operations are performed atomically: either all changes are
applied, or none if an error occurs.

- `setMany` stores multiple key-value pairs.
- `getMany` retrieves multiple keys at once, returning `null` for any keys that don’t exist.
- `removeMany` deletes multiple keys; non-existing keys are ignored without errors.

```typescript
await userStorage.setMany({
  email: "john@example.com",
  age: "30",
});

const data = await userStorage.getMany(["email", "age", "username"]);
console.log(data);
// {
//   email: "john@example.com",
//   age: "30",
//   username: null, // key doesn't exist
// }

// non-existing keys are ignored
await userStorage.removeMany(["email", "age", "not-here"]);
```

### Read all keys

To retrieve all keys currently used in the storage instance, use `getAllKeys`:

```typescript
await userStorage.setMany({
  email: "john@example.com",
  age: "30",
});

const keys = await userStorage.getAllKeys();
console.log(keys); // ["email", "age"]
```

### Clearing storage

To remove all data from a storage instance, use `clear`:

```typescript
await userStorage.setMany({
  email: "john@example.com",
  age: "30",
});

await userStorage.clear();
const keys = await userStorage.getAllKeys();
console.log(keys); // []
```

## Checking and deleting a scoped database

Use `asyncStorageExists(name)` to check whether an account has a database on this device.
Neither `createAsyncStorage(name)` nor `asyncStorageExists(name)` creates a database on disk.
The first storage operation opens the database. Calling `clear()` removes its keys and keeps the database.

When removing an account, finish pending operations and stop native observers before calling
`deleteAsyncStorage(name)`. This closes the cached connection and removes the named database.
Deleting a missing database succeeds. Other names and the default legacy storage stay intact.

```typescript
import {
  asyncStorageExists,
  createAsyncStorage,
  deleteAsyncStorage,
} from "@react-native-async-storage/async-storage";

const name = "user-42";
const account = createAsyncStorage(name);
await account.setItem("theme", "dark");
await account.clear();
await asyncStorageExists(name); // true

await deleteAsyncStorage(name);
await asyncStorageExists(name); // false
await account.getItem("theme"); // null, opens a new empty database
```

Both functions take a single [database name](db-naming.md). Empty names, `.`, `..`, path separators
and null characters are rejected. Choose unique names that differ by more than letter case.

- On Android, iOS and macOS, deletion rejects if a native operation or flow is active.
  A call racing with deletion may receive a closed storage error. Wait for deletion to finish before reusing the name.
  Native callers should use the same storage registry for all access to that name and request
  a fresh handle after deletion. The registry cannot close independently opened connections.
- On the web, database names are shared across the origin. Reserve each name for AsyncStorage.
  The check uses `indexedDB.databases()` and reports whether the name exists at that moment.
  Deletion rejects incompatible schemas. Two databases with the exact same layout cannot be distinguished by schema.
  If another tab holds a connection open, deletion and subsequent operations on that name wait for it to close.
  You can still check existence while waiting.
- On Windows and visionOS, `asyncStorageExists` returns `false` and `deleteAsyncStorage` rejects
  with an `AsyncStorageError`. Both leave legacy storage untouched.
