/*---------------------------------------------------------------------------------------------
*  Copyright (c) Microsoft Corporation. All rights reserved.
*  Licensed under the MIT License. See License.txt in the project root for license information.
*--------------------------------------------------------------------------------------------*/

import Foundation
import CryptoKit

class ES384Error: VerifiedIdError
{
    static let InvalidSecretType = ES384Error(message: "Invalid Secret Type", code: "invalid_secret_type")
    static let InvalidSecretSize = ES384Error(message: "Invalid Secret Size", code: "invalid_secret_size")
}

/// ECDSA using P-384 and SHA-384.
struct ES384: Signing
{
    func sign(message: Data, withSecret secret: VCCryptoSecret) throws -> Data
    {
        guard let secret = secret as? Secret else
        {
            throw ES384Error.InvalidSecretType
        }

        var rawSignature = Data()
        try secret.withUnsafeBytes { secretPtr in
            let rawKey = secretPtr.bindMemory(to: UInt8.self)
            guard rawKey.count == 48 else
            {
                throw ES384Error.InvalidSecretSize
            }

            let privateKey = try P384.Signing.PrivateKey(rawRepresentation: rawKey)
            rawSignature = try privateKey.signature(for: message).rawRepresentation
        }
        return rawSignature
    }

    func isValidSignature(signature: Data,
                          forMessage message: Data,
                          usingPublicKey publicKey: PublicKey) throws -> Bool
    {
        let key = try P384.Signing.PublicKey(rawRepresentation: publicKey.uncompressedValue)
        let signature = try P384.Signing.ECDSASignature(rawRepresentation: signature)
        return key.isValidSignature(signature, for: message)
    }

    func createPublicKey(forSecret secret: VCCryptoSecret) throws -> PublicKey
    {
        guard let secret = secret as? Secret else
        {
            throw ES384Error.InvalidSecretType
        }

        var publicKey: ES384PublicKey?
        try secret.withUnsafeBytes { secretPtr in
            let rawKey = secretPtr.bindMemory(to: UInt8.self)
            guard rawKey.count == 48 else
            {
                throw ES384Error.InvalidSecretSize
            }

            let privateKey = try P384.Signing.PrivateKey(rawRepresentation: rawKey)
            publicKey = ES384PublicKey(uncompressedPublicKey: privateKey.publicKey.rawRepresentation)
        }

        guard let publicKey = publicKey else
        {
            throw ES384Error(message: "Unable to create public key.", code: "invalid_public_key")
        }
        return publicKey
    }

    func createPublicKey(fromJWK key: JWK) throws -> PublicKey
    {
        guard key.keyType == "EC" else
        {
            throw ES384Error(message: "JWK contains invalid key type: \(key.keyType).",
                             code: "invalid_keytype")
        }
        guard key.curve == SupportedCurve.P384.rawValue else
        {
            throw ES384Error(message: "JWK contains invalid curve type: \(key.curve ?? "").",
                             code: "invalid_curve")
        }
        guard let x = key.x,
              let y = key.y,
              let publicKey = ES384PublicKey(x: x, y: y) else
        {
            throw ES384Error(message: "Missing Key Material in JWK.", code: "missing_key_material")
        }
        return publicKey
    }
}
