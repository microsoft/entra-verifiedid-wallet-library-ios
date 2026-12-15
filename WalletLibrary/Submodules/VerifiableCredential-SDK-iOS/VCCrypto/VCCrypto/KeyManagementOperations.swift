/*---------------------------------------------------------------------------------------------
*  Copyright (c) Microsoft Corporation. All rights reserved.
*  Licensed under the MIT License. See License.txt in the project root for license information.
*--------------------------------------------------------------------------------------------*/

/// Operations that are involved in key management.
struct KeyManagementOperations: KeyManagementOperating {

    private let secretStore: SecretStoring
    
    private let sdkConfiguration: VCSDKConfigurable
    
    init(sdkConfiguration: VCSDKConfigurable = VCSDKConfiguration.sharedInstance) {
        self.init(secretStore: KeychainSecretStore(), sdkConfiguration: sdkConfiguration)
    }
    
    init(secretStore: SecretStoring, sdkConfiguration: VCSDKConfigurable) {
        self.secretStore = secretStore
        self.sdkConfiguration = sdkConfiguration
    }
    
    func generateKey(algorithm: String) throws -> VCCryptoSecret {
        let accessGroup = sdkConfiguration.accessGroupIdentifier
        if try itemTypeCode(for: algorithm) == P384PrivateKeySecret.itemTypeCode {
            return try P384PrivateKeySecret(withStore: secretStore, inAccessGroup: accessGroup)
        }
        let key = try Random32BytesSecret(withStore: secretStore, inAccessGroup: accessGroup)
        return key
    }
    
    func retrieveKeyFromStorage(withId id: UUID) -> VCCryptoSecret {
        let accessGroup = sdkConfiguration.accessGroupIdentifier
        return Random32BytesSecret(withStore: secretStore, andId: id, inAccessGroup: accessGroup)
    }

    func retrieveKeyFromStorage(withId id: UUID, algorithm: String) throws -> VCCryptoSecret {
        if try itemTypeCode(for: algorithm) == P384PrivateKeySecret.itemTypeCode {
            return P384PrivateKeySecret(withStore: secretStore, andId: id,
                                        inAccessGroup: sdkConfiguration.accessGroupIdentifier)
        }
        return retrieveKeyFromStorage(withId: id)
    }
    
    func save(key: Data, withId id: UUID) throws {

        // Take a copy of the key to let the store dispose of it
        var data = Data()
        data.append(key)

        // Format the item type code
        let itemTypeCode = String(format: "r%02dB", data.count)

        // Store down
        try secretStore.saveSecret(id: id,
                                   itemTypeCode: itemTypeCode,
                                   accessGroup: sdkConfiguration.accessGroupIdentifier,
                                   value: &data)
    }

    func deleteKey(withId id: UUID, algorithm: String) throws {

        let itemTypeCode = try itemTypeCode(for: algorithm)
        let accessGroup = sdkConfiguration.accessGroupIdentifier
        do {
            let _ = try secretStore.getSecret(id: id,
                                              itemTypeCode: itemTypeCode,
                                              accessGroup: accessGroup)
            
            // If we get here the key exists, so we can delete it
            try secretStore.deleteSecret(id: id, itemTypeCode: itemTypeCode, accessGroup: accessGroup)
        }
        catch SecretStoringError.itemNotFound {
            /* There's no key so nothing to delete */
        }
    }

    func getKey(withId id: UUID, algorithm: String) throws -> Data {

        return try secretStore.getSecret(id: id,
                                         itemTypeCode: itemTypeCode(for: algorithm),
                                         accessGroup: sdkConfiguration.accessGroupIdentifier)

    }

    private func itemTypeCode(for algorithm: String) throws -> String {
        switch algorithm.uppercased() {
        case "ES384", SupportedCurve.P384.rawValue:
            return P384PrivateKeySecret.itemTypeCode
        case "ES256", SupportedCurve.P256.rawValue,
             SupportedCurve.ES256K.rawValue, SupportedCurve.SECP256K.rawValue:
            return Random32BytesSecret.itemTypeCode
        default:
            throw CryptoOperationsError.signingAlgorithmNotSupported(algorithm)
        }
    }
}
