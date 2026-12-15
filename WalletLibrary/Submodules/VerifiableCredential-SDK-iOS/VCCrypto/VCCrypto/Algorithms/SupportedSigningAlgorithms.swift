/*---------------------------------------------------------------------------------------------
*  Copyright (c) Microsoft Corporation. All rights reserved.
*  Licensed under the MIT License. See License.txt in the project root for license information.
*--------------------------------------------------------------------------------------------*/


/// Algorithms that are currently supported by this library and which operations are implemented.
struct SupportedSigningAlgorithms {
    
    func algorithms() -> [String: SigningAlgorithm] {
        let es256k = SigningAlgorithm(curve: SupportedCurve.ES256K.rawValue,
                                      algorithm: ES256k(),
                                      supportedSigningOperations: [.Verification, .GetPublicKey, .Signing])
        
        let secp256k = SigningAlgorithm(curve: SupportedCurve.SECP256K.rawValue,
                                        algorithm: ES256k(),
                                        supportedSigningOperations: [.Verification, .GetPublicKey, .Signing])
        
        let edDSA = SigningAlgorithm(curve: SupportedCurve.ED25519.rawValue,
                                     algorithm: EdDSA(),
                                     supportedSigningOperations: [.Verification])
        
        let p256 = SigningAlgorithm(curve: SupportedCurve.P256.rawValue,
                                    algorithm: ES256(),
                                    supportedSigningOperations: [.Verification, .GetPublicKey, .Signing])
        
        let es256 = SigningAlgorithm(curve: "ES256",
                                    algorithm: ES256(),
                                    supportedSigningOperations: [.Verification, .GetPublicKey, .Signing])

        let p384 = SigningAlgorithm(curve: SupportedCurve.P384.rawValue,
                                    algorithm: ES384(),
                                    supportedSigningOperations: [.Verification, .GetPublicKey, .Signing])

        let es384 = SigningAlgorithm(curve: "ES384",
                                     algorithm: ES384(),
                                     supportedSigningOperations: [.Verification, .GetPublicKey, .Signing])

        let p521 = SigningAlgorithm(curve: SupportedCurve.P521.rawValue,
                                    algorithm: ES512(),
                                    supportedSigningOperations: [.Verification, .GetPublicKey, .Signing])

        let es512 = SigningAlgorithm(curve: "ES512",
                                     algorithm: ES512(),
                                     supportedSigningOperations: [.Verification, .GetPublicKey, .Signing])
        
        return [
            es256k.curve: es256k,
            edDSA.curve: edDSA,
            p256.curve: p256,
            es256.curve: es256,
            p384.curve: p384,
            es384.curve: es384,
            p521.curve: p521,
            es512.curve: es512,
            secp256k.curve: secp256k
        ]
    }
}
