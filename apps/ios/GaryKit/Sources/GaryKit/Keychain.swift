import Foundation

#if canImport(Security)
    import Security

    public struct KeychainError: Error, Sendable, Equatable, LocalizedError {
        public var status: Int32
        public var errorDescription: String? { "The Keychain said no (\(status))." }
    }

    /// One generic password item. The app and the share extension share it through a Keychain
    /// access group; where the build has no such entitlement (an unsigned simulator build in CI)
    /// it falls back to the app's own Keychain.
    public struct KeychainItem: Sendable {
        public let service: String
        public let account: String
        public let accessGroup: String?

        public init(service: String, account: String, accessGroup: String? = nil) {
            self.service = service
            self.account = account
            self.accessGroup = (accessGroup?.isEmpty ?? true) ? nil : accessGroup
        }

        private func query(group: String?) -> [String: Any] {
            var query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: account,
            ]
            if let group { query[kSecAttrAccessGroup as String] = group }
            return query
        }

        /// Run `body` with the access group, and again without it when the build lacks the
        /// entitlement for it.
        private func withGroup(_ body: (String?) -> OSStatus) -> OSStatus {
            let status = body(accessGroup)
            if status == errSecMissingEntitlement, accessGroup != nil { return body(nil) }
            return status
        }

        public func save(_ data: Data) throws {
            let status = withGroup { group -> OSStatus in
                let query = self.query(group: group)
                let update: [String: Any] = [
                    kSecValueData as String: data,
                    kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
                ]
                var result = SecItemUpdate(query as CFDictionary, update as CFDictionary)
                if result == errSecItemNotFound {
                    var add = query
                    for (key, value) in update { add[key] = value }
                    result = SecItemAdd(add as CFDictionary, nil)
                }
                return result
            }
            guard status == errSecSuccess else { throw KeychainError(status: status) }
        }

        public func load() throws -> Data? {
            var found: Data?
            let status = withGroup { group -> OSStatus in
                var query = self.query(group: group)
                query[kSecReturnData as String] = true
                query[kSecMatchLimit as String] = kSecMatchLimitOne
                var item: CFTypeRef?
                let result = SecItemCopyMatching(query as CFDictionary, &item)
                found = item as? Data
                return result
            }
            if status == errSecItemNotFound { return nil }
            guard status == errSecSuccess else { throw KeychainError(status: status) }
            return found
        }

        public func delete() throws {
            let status = withGroup { group in SecItemDelete(self.query(group: group) as CFDictionary) }
            guard status == errSecSuccess || status == errSecItemNotFound else {
                throw KeychainError(status: status)
            }
        }
    }

    /// Where the app keeps its connection to Gary: the URL and the token, in the Keychain.
    public struct ConnectionStore: Sendable {
        public let item: KeychainItem
        private let sharedConnection: URL?

        public init(accessGroup: String? = nil, account: String = "connection", sharedContainer: URL? = nil) {
            item = KeychainItem(service: "com.example.gary", account: account, accessGroup: accessGroup)
            sharedConnection = sharedContainer?.appendingPathComponent("gary-connection.json")
        }

        public init(bundle: Bundle) {
            let sideStoreGroup = bundle.object(forInfoDictionaryKey: "GarySideStoreGroup") as? String
            let provisionedGroups = bundle.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] ?? []
            let sharedGroup = sideStoreGroup.flatMap { source in
                provisionedGroups.first { $0 == source || $0.hasPrefix(source + ".") }
            }
            let container = sharedGroup.flatMap {
                FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0)
            }
            let keychainGroup = sideStoreGroup == nil
                ? bundle.object(forInfoDictionaryKey: "GaryKeychainGroup") as? String
                : nil
            self.init(accessGroup: keychainGroup, sharedContainer: container)
        }

        public func load() -> Connection? {
            if let data = try? item.load(), let connection = try? JSONDecoder().decode(Connection.self, from: data) {
                return connection
            }
            guard let sharedConnection, let data = try? Data(contentsOf: sharedConnection) else { return nil }
            return try? JSONDecoder().decode(Connection.self, from: data)
        }

        public func save(_ connection: Connection) throws {
            let data = try JSONEncoder().encode(connection)
            try item.save(data)
            if let sharedConnection {
                try FileManager.default.createDirectory(
                    at: sharedConnection.deletingLastPathComponent(), withIntermediateDirectories: true)
                try data.write(to: sharedConnection, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            }
        }

        public func clear() throws {
            try item.delete()
            if let sharedConnection, FileManager.default.fileExists(atPath: sharedConnection.path) {
                try FileManager.default.removeItem(at: sharedConnection)
            }
        }
    }
#endif
