---
"@react-native-async-storage/async-storage": patch
---

iOS legacy storage failures now reject with `userInfo.type` "LegacyStorageException" (as on Android) and a message that carries the underlying cause, such as an out-of-space write, instead of only the operation name.
