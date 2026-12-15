/*---------------------------------------------------------------------------------------------
*  Copyright (c) Microsoft Corporation. All rights reserved.
*  Licensed under the MIT License. See License.txt in the project root for license information.
*--------------------------------------------------------------------------------------------*/

import Foundation
import CryptoKit

/// A P-384 private key stored in the keychain as 48 raw bytes.
final class P384PrivateKeySecret: Secret
{
    static var itemTypeCode: String = "r48B"

    let id: UUID
    let accessGroup: String?
    private let store: SecretStoring

    init(withStore store: SecretStoring, andId id: UUID, inAccessGroup accessGroup: String? = nil)
    {
        self.store = store
        self.id = id
        self.accessGroup = accessGroup
    }

    init(withStore store: SecretStoring, inAccessGroup accessGroup: String? = nil) throws
    {
        self.store = store
        self.id = UUID()
        self.accessGroup = accessGroup

        var value = P384.Signing.PrivateKey().rawRepresentation
        defer { erase(&value) }
        try store.saveSecret(id: id, itemTypeCode: Self.itemTypeCode, accessGroup: accessGroup, value: &value)
    }

    func withUnsafeBytes(_ body: (UnsafeRawBufferPointer) throws -> Void) throws
    {
        var value = try store.getSecret(id: id, itemTypeCode: Self.itemTypeCode, accessGroup: accessGroup)
        defer { erase(&value) }
        try value.withUnsafeBytes(body)
    }

    func isValidKey() throws
    {
        try withUnsafeBytes { bytes in
            _ = try P384.Signing.PrivateKey(rawRepresentation: bytes)
        }
    }

    func migrateKey(fromAccessGroup currentAccessGroup: String?) throws
    {
        guard currentAccessGroup != accessGroup else { return }
        var value = try store.getSecret(id: id, itemTypeCode: Self.itemTypeCode, accessGroup: currentAccessGroup)
        defer { erase(&value) }
        try store.deleteSecret(id: id, itemTypeCode: Self.itemTypeCode, accessGroup: currentAccessGroup)
        try store.saveSecret(id: id, itemTypeCode: Self.itemTypeCode, accessGroup: accessGroup, value: &value)
    }

    private func erase(_ value: inout Data)
    {
        let count = value.count
        value.withUnsafeMutableBytes { bytes in
            _ = memset_s(bytes.baseAddress, count, 0, count)
        }
    }
}
