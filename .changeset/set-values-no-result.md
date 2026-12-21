---
"@react-native-async-storage/async-storage": patch
---

`setItem` and `setMany` no longer pass the stored entries back from native code to JavaScript, where they were discarded.
