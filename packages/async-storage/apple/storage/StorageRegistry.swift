#if !os(visionOS) // not supported
    import React
    import SharedAsyncStorage

    /**
     * StorageRegistry is a singleton responsible for managing and providing access to SharedStorage and
     * RNStorage instances in a thread-safe manner.
     */
    @objc
    public class StorageRegistry: NSObject {
        @objc
        public static let shared = StorageRegistry()

        private let lock = NSLock()
        private let storages = SharedStorageRegistry()
        private var rnStorages: [String: RNStorage] = [:]

        override private init() {
            super.init()
        }

        @objc
        public func getRNStorage(dbName: String) -> RNStorage {
            lock.lock()
            defer {
                lock.unlock()
            }

            return rnStorages[dbName] ?? {
                let storage = storages.getStorage(context: PlatformContext.Instance(), databaseName: dbName)
                let rnStorage = RNStorage(db: storage)
                rnStorages[dbName] = rnStorage
                return rnStorage
            }()
        }

        public func getStorage(dbName: String) -> SharedStorage {
            lock.lock()
            defer {
                lock.unlock()
            }

            return storages.getStorage(context: PlatformContext.Instance(), databaseName: dbName)
        }

        @objc
        public func storageExists(
            dbName: String,
            resolver: @escaping RCTPromiseResolveBlock,
            rejecter: @escaping RCTPromiseRejectBlock
        ) {
            runWithReject(rejecter) {
                let exists = try self.lock.withLock {
                    try self.storages.exists(context: PlatformContext.Instance(), databaseName: dbName)
                }
                resolver(exists)
            }
        }

        @objc
        public func deleteStorage(
            dbName: String,
            resolver: @escaping RCTPromiseResolveBlock,
            rejecter: @escaping RCTPromiseRejectBlock
        ) {
            runWithReject(rejecter) {
                try self.lock.withLock {
                    self.rnStorages.removeValue(forKey: dbName)
                    try self.storages.delete(context: PlatformContext.Instance(), databaseName: dbName)
                }
                resolver(nil)
            }
        }
    }
#endif
