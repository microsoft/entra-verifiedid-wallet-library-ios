/*---------------------------------------------------------------------------------------------
*  Copyright (c) Microsoft Corporation. All rights reserved.
*  Licensed under the MIT License. See License.txt in the project root for license information.
*--------------------------------------------------------------------------------------------*/

import Foundation

/// A P-384 public key, stored as the concatenation of its X and Y coordinates.
class ES384PublicKey: EllipticCurvePublicKey
{
    let algorithm = "ES384"
    let curve = SupportedCurve.P384.rawValue
    let x: Data
    let y: Data
    let uncompressedValue: Data

    init?(uncompressedPublicKey: Data)
    {
        guard uncompressedPublicKey.count == 96 else { return nil }
        self.x = uncompressedPublicKey.prefix(48)
        self.y = uncompressedPublicKey.suffix(48)
        self.uncompressedValue = uncompressedPublicKey
    }

    init?(x: Data, y: Data)
    {
        guard x.count == 48, y.count == 48 else { return nil }
        self.x = x
        self.y = y
        self.uncompressedValue = x + y
    }
}
