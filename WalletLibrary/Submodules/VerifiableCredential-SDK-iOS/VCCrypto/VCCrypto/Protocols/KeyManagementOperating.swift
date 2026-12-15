/*---------------------------------------------------------------------------------------------
*  Copyright (c) Microsoft Corporation. All rights reserved.
*  Licensed under the MIT License. See License.txt in the project root for license information.
*--------------------------------------------------------------------------------------------*/

/// Operations that involve managing keys.
protocol KeyManagementOperating {
    
    /// Generate a new key and return the secret.
    func generateKey(algorithm: String) throws -> VCCryptoSecret
    
    /// Retrieve key from storage.
    func retrieveKeyFromStorage(withId id: UUID) -> VCCryptoSecret

    /// Retrieve a key reference using the storage type for its algorithm.
    func retrieveKeyFromStorage(withId id: UUID, algorithm: String) throws -> VCCryptoSecret
    
    /// Save key with uner a particular id.
    func save(key: Data, withId id: UUID) throws
    
    /// Delete key from key stoage.
    func deleteKey(withId id: UUID, algorithm: String) throws
    
    /// Get key from stroage and return raw value.
    func getKey(withId id: UUID, algorithm: String) throws -> Data
}

extension KeyManagementOperating
{
    func generateKey() throws -> VCCryptoSecret
    {
        return try generateKey(algorithm: SupportedCurve.ES256K.rawValue)
    }

    func deleteKey(withId id: UUID) throws
    {
        try deleteKey(withId: id, algorithm: SupportedCurve.ES256K.rawValue)
    }

    func getKey(withId id: UUID) throws -> Data
    {
        // Legacy P-256 and secp256k1 keys share the r32B storage type. This only
        // retrieves raw bytes; the holder's stored algorithm still controls signing.
        return try getKey(withId: id, algorithm: SupportedCurve.ES256K.rawValue)
    }
}
