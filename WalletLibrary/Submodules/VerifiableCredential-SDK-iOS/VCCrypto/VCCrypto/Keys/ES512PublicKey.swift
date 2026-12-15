/*---------------------------------------------------------------------------------------------
*  Copyright (c) Microsoft Corporation. All rights reserved.
*  Licensed under the MIT License. See License.txt in the project root for license information.
*--------------------------------------------------------------------------------------------*/

import Foundation

/// A P-521 public key, stored as the concatenation of its X and Y coordinates.
class ES512PublicKey: EllipticCurvePublicKey
{
    let algorithm = "ES512"
    let curve = SupportedCurve.P521.rawValue
    let x: Data
    let y: Data
    let uncompressedValue: Data

    init?(uncompressedPublicKey: Data)
    {
        guard uncompressedPublicKey.count == 132 else { return nil }
        self.x = uncompressedPublicKey.prefix(66)
        self.y = uncompressedPublicKey.suffix(66)
        self.uncompressedValue = uncompressedPublicKey
    }

    init?(x: Data, y: Data)
    {
        guard x.count == 66, y.count == 66 else { return nil }
        self.x = x
        self.y = y
        self.uncompressedValue = x + y
    }
}
