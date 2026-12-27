---
"@react-native-async-storage/async-storage": minor
---

Add `asyncStorageExists(name)` to check for a scoped database without creating it and `deleteAsyncStorage(name)` to remove the database and its contents.

The Jest mock now keeps the default storage separate from a scoped database named `"legacy"`, matching the runtime.
