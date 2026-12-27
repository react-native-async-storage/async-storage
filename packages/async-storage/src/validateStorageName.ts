import { AsyncStorageError } from "./AsyncStorageError";

// Lifecycle operations address one named database, never a path.
export function validateStorageName(name: string): void {
  if (
    typeof name !== "string" ||
    !name ||
    name === "." ||
    name === ".." ||
    name.includes("/") ||
    name.includes("\\") ||
    name.includes("\0")
  ) {
    throw AsyncStorageError.jsError(
      "Expected a non-empty database name without path components.",
      AsyncStorageError.Type.OtherStorageError
    );
  }
}
