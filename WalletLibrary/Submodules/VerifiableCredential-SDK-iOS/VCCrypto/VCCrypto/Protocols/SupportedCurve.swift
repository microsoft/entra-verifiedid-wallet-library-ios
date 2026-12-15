/*---------------------------------------------------------------------------------------------
*  Copyright (c) Microsoft Corporation. All rights reserved.
*  Licensed under the MIT License. See License.txt in the project root for license information.
*--------------------------------------------------------------------------------------------*/

/// Supported curve algorithms used for signing/verification
enum SupportedCurve: String {
    case ED25519 = "ED25519"
    case ES256K = "ES256K"
    case SECP256K = "SECP256K1"
    case P256 = "P-256"
    case P384 = "P-384"
    case P521 = "P-521"
}
