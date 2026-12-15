/*---------------------------------------------------------------------------------------------
*  Copyright (c) Microsoft Corporation. All rights reserved.
*  Licensed under the MIT License. See License.txt in the project root for license information.
*--------------------------------------------------------------------------------------------*/

import XCTest
import CryptoKit
@testable import WalletLibrary

class AdditionalECDSATests: XCTestCase
{
    private let message = Data("hello world".utf8)

    func testP384_RegisteredAliasesSignAndVerifyWithJWK() throws
    {
        let privateKey = P384.Signing.PrivateKey()
        let secret = EphemeralSecret(with: privateKey.rawRepresentation)
        let operations = CryptoOperations()
        let rawPublicKey = privateKey.publicKey.rawRepresentation
        let jwk = makeJWK(curve: "P-384",
                          x: Data(rawPublicKey.prefix(48)),
                          y: Data(rawPublicKey.suffix(48)))
        let importedKey = try operations.getPublicKey(fromJWK: jwk)
        XCTAssertEqual(importedKey.algorithm, "ES384")
        XCTAssertEqual(importedKey.uncompressedValue, rawPublicKey)

        for alias in ["P-384", "ES384"]
        {
            let publicKey = try operations.getPublicKey(fromSecret: secret, algorithm: alias)
            XCTAssertEqual(publicKey.uncompressedValue, rawPublicKey)
            let signature = try operations.sign(message: message, usingSecret: secret, algorithm: alias)
            XCTAssertEqual(signature.count, 96)
            let cryptoKitSignature = try P384.Signing.ECDSASignature(rawRepresentation: signature)
            XCTAssertTrue(privateKey.publicKey.isValidSignature(cryptoKitSignature, for: message))
            XCTAssertTrue(try operations.verify(signature: signature, forMessage: message,
                                                usingPublicKey: importedKey))
            XCTAssertFalse(try operations.verify(signature: signature, forMessage: Data("changed".utf8),
                                                 usingPublicKey: importedKey))
        }

        let signature = try privateKey.signature(for: message).rawRepresentation
        XCTAssertTrue(try operations.verify(signature: signature, forMessage: message,
                                            usingPublicKey: importedKey))
        let otherKey = try operations.getPublicKey(fromSecret: EphemeralSecret(with: P384.Signing.PrivateKey().rawRepresentation),
                                                   algorithm: "ES384")
        XCTAssertFalse(try operations.verify(signature: signature, forMessage: message, usingPublicKey: otherKey))
    }

    func testP521_RegisteredAliasesSignAndVerifyWithJWK() throws
    {
        let privateKey = P521.Signing.PrivateKey()
        let secret = EphemeralSecret(with: privateKey.rawRepresentation)
        let operations = CryptoOperations()
        let rawPublicKey = privateKey.publicKey.rawRepresentation
        let jwk = makeJWK(curve: "P-521",
                          x: Data(rawPublicKey.prefix(66)),
                          y: Data(rawPublicKey.suffix(66)))
        let importedKey = try operations.getPublicKey(fromJWK: jwk)
        XCTAssertEqual(importedKey.algorithm, "ES512")
        XCTAssertEqual(importedKey.uncompressedValue, rawPublicKey)

        for alias in ["P-521", "ES512"]
        {
            let publicKey = try operations.getPublicKey(fromSecret: secret, algorithm: alias)
            XCTAssertEqual(publicKey.uncompressedValue, rawPublicKey)
            let signature = try operations.sign(message: message, usingSecret: secret, algorithm: alias)
            XCTAssertEqual(signature.count, 132)
            let cryptoKitSignature = try P521.Signing.ECDSASignature(rawRepresentation: signature)
            XCTAssertTrue(privateKey.publicKey.isValidSignature(cryptoKitSignature, for: message))
            XCTAssertTrue(try operations.verify(signature: signature, forMessage: message,
                                                usingPublicKey: importedKey))
            XCTAssertFalse(try operations.verify(signature: signature, forMessage: Data("changed".utf8),
                                                 usingPublicKey: importedKey))
        }

        let signature = try privateKey.signature(for: message).rawRepresentation
        XCTAssertTrue(try operations.verify(signature: signature, forMessage: message,
                                            usingPublicKey: importedKey))
        let otherKey = try operations.getPublicKey(fromSecret: EphemeralSecret(with: P521.Signing.PrivateKey().rawRepresentation),
                                                   algorithm: "ES512")
        XCTAssertFalse(try operations.verify(signature: signature, forMessage: message, usingPublicKey: otherKey))
    }

    func testAlgorithms_WithInvalidSecrets_ThrowErrors()
    {
        let algorithms: [(Signing, Int)] = [(ES384(), 48), (ES512(), 66)]
        for (algorithm, size) in algorithms
        {
            let invalidSecret = MockCryptoSecret(id: UUID())
            XCTAssertThrowsError(try algorithm.sign(message: message, withSecret: invalidSecret)) { error in
                XCTAssertEqual((error as? VerifiedIdError)?.code, "invalid_secret_type")
            }
            XCTAssertThrowsError(try algorithm.createPublicKey(forSecret: invalidSecret)) { error in
                XCTAssertEqual((error as? VerifiedIdError)?.code, "invalid_secret_type")
            }

            for invalidSize in [32, size - 1, size + 1]
            {
                let secret = EphemeralSecret(with: Data(count: invalidSize))
                XCTAssertThrowsError(try algorithm.sign(message: message, withSecret: secret)) { error in
                    XCTAssertEqual((error as? VerifiedIdError)?.code, "invalid_secret_size")
                }
                XCTAssertThrowsError(try algorithm.createPublicKey(forSecret: secret)) { error in
                    XCTAssertEqual((error as? VerifiedIdError)?.code, "invalid_secret_size")
                }
            }

            let zeroSecret = EphemeralSecret(with: Data(count: size))
            XCTAssertThrowsError(try algorithm.sign(message: message, withSecret: zeroSecret))
            XCTAssertThrowsError(try algorithm.createPublicKey(forSecret: zeroSecret))
        }
    }

    func testAlgorithms_WithInvalidJWK_ThrowErrors()
    {
        let algorithms: [(Signing, String, Int)] = [(ES384(), "P-384", 48), (ES512(), "P-521", 66)]
        for (algorithm, curve, size) in algorithms
        {
            let coordinate = Data(count: size)
            let invalidKeyType = makeJWK(keyType: "RSA", curve: curve, x: coordinate, y: coordinate)
            XCTAssertThrowsError(try algorithm.createPublicKey(fromJWK: invalidKeyType)) { error in
                XCTAssertEqual((error as? VerifiedIdError)?.code, "invalid_keytype")
            }
            let invalidCurve = makeJWK(curve: "P-256", x: coordinate, y: coordinate)
            XCTAssertThrowsError(try algorithm.createPublicKey(fromJWK: invalidCurve)) { error in
                XCTAssertEqual((error as? VerifiedIdError)?.code, "invalid_curve")
            }
            let invalidCoordinates: [(Data?, Data?)] = [
                (nil, coordinate),
                (coordinate, nil),
                (Data(count: size - 1), coordinate),
                (coordinate, Data(count: size + 1))
            ]
            for (x, y) in invalidCoordinates
            {
                let jwk = makeJWK(curve: curve, x: x, y: y)
                XCTAssertThrowsError(try algorithm.createPublicKey(fromJWK: jwk)) { error in
                    XCTAssertEqual((error as? VerifiedIdError)?.code, "missing_key_material")
                }
            }
        }
    }

    func testAlgorithms_WithMalformedSignaturesAndWrongCurveKeys_Throw() throws
    {
        let p384Key = try ES384().createPublicKey(forSecret: EphemeralSecret(with: P384.Signing.PrivateKey().rawRepresentation))
        let p521Key = try ES512().createPublicKey(forSecret: EphemeralSecret(with: P521.Signing.PrivateKey().rawRepresentation))
        XCTAssertThrowsError(try ES384().isValidSignature(signature: Data(count: 95),
                                                         forMessage: message, usingPublicKey: p384Key))
        XCTAssertThrowsError(try ES512().isValidSignature(signature: Data(count: 131),
                                                         forMessage: message, usingPublicKey: p521Key))
        XCTAssertThrowsError(try ES384().isValidSignature(signature: Data(count: 96),
                                                         forMessage: message, usingPublicKey: p521Key))
        XCTAssertThrowsError(try ES512().isValidSignature(signature: Data(count: 132),
                                                         forMessage: message, usingPublicKey: p384Key))
    }

    func testPublicKeyInitializers_RejectIncorrectCoordinateLengths()
    {
        XCTAssertNil(ES384PublicKey(uncompressedPublicKey: Data(count: 97)))
        XCTAssertNil(ES384PublicKey(x: Data(count: 47), y: Data(count: 48)))
        XCTAssertNil(ES384PublicKey(x: Data(count: 48), y: Data(count: 49)))
        XCTAssertNil(ES512PublicKey(uncompressedPublicKey: Data(count: 133)))
        XCTAssertNil(ES512PublicKey(x: Data(count: 65), y: Data(count: 66)))
        XCTAssertNil(ES512PublicKey(x: Data(count: 66), y: Data(count: 67)))
    }

    private func makeJWK(keyType: String = "EC", curve: String, x: Data?, y: Data?) -> JWK
    {
        return JWK(keyType: keyType, keyId: "test-key", key: nil, curve: curve,
                   use: nil, x: x, y: y, d: nil)
    }
}
