/*---------------------------------------------------------------------------------------------
*  Copyright (c) Microsoft Corporation. All rights reserved.
*  Licensed under the MIT License. See License.txt in the project root for license information.
*--------------------------------------------------------------------------------------------*/

import Foundation
import CryptoKit

class ES512Error: VerifiedIdError
{
    static let InvalidSecretType = ES512Error(message: "Invalid Secret Type", code: "invalid_secret_type")
    static let InvalidSecretSize = ES512Error(message: "Invalid Secret Size", code: "invalid_secret_size")
}

/// ECDSA using P-521 and SHA-512.
struct ES512: Signing
{
    func sign(message: Data, withSecret secret: VCCryptoSecret) throws -> Data
    {
        guard let secret = secret as? Secret else
        {
            throw ES512Error.InvalidSecretType
        }

        var rawSignature = Data()
        try secret.withUnsafeBytes { secretPtr in
            let rawKey = secretPtr.bindMemory(to: UInt8.self)
            guard rawKey.count == 66 else
            {
                throw ES512Error.InvalidSecretSize
            }

            let privateKey = try P521.Signing.PrivateKey(rawRepresentation: rawKey)
            rawSignature = try privateKey.signature(for: message).rawRepresentation
        }
        return rawSignature
    }

    func isValidSignature(signature: Data,
                          forMessage message: Data,
                          usingPublicKey publicKey: PublicKey) throws -> Bool
    {
        let key = try P521.Signing.PublicKey(rawRepresentation: publicKey.uncompressedValue)
        let signature = try P521.Signing.ECDSASignature(rawRepresentation: signature)
        return key.isValidSignature(signature, for: message)
    }

    func createPublicKey(forSecret secret: VCCryptoSecret) throws -> PublicKey
    {
        guard let secret = secret as? Secret else
        {
            throw ES512Error.InvalidSecretType
        }

        var publicKey: ES512PublicKey?
        try secret.withUnsafeBytes { secretPtr in
            let rawKey = secretPtr.bindMemory(to: UInt8.self)
            guard rawKey.count == 66 else
            {
                throw ES512Error.InvalidSecretSize
            }

            let privateKey = try P521.Signing.PrivateKey(rawRepresentation: rawKey)
            publicKey = ES512PublicKey(uncompressedPublicKey: privateKey.publicKey.rawRepresentation)
        }

        guard let publicKey = publicKey else
        {
            throw ES512Error(message: "Unable to create public key.", code: "invalid_public_key")
        }
        return publicKey
    }

    func createPublicKey(fromJWK key: JWK) throws -> PublicKey
    {
        guard key.keyType == "EC" else
        {
            throw ES512Error(message: "JWK contains invalid key type: \(key.keyType).",
                             code: "invalid_keytype")
        }
        guard key.curve == SupportedCurve.P521.rawValue else
        {
            throw ES512Error(message: "JWK contains invalid curve type: \(key.curve ?? "").",
                             code: "invalid_curve")
        }
        guard let x = key.x,
              let y = key.y,
              let publicKey = ES512PublicKey(x: x, y: y) else
        {
            throw ES512Error(message: "Missing Key Material in JWK.", code: "missing_key_material")
        }
        return publicKey
    }
}
