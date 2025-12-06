//
//  TOTPGenerator.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/23/25.
//

import Foundation
import CryptoKit

struct TOTPGenerator {
    let secret: Data
    let digits: Int
    let period: TimeInterval
    let algorithm: Algorithm

    // --- CORRECTION: Made Algorithm Codable ---
    enum Algorithm: String, Codable {
        case sha1, sha256, sha512
    }

    func generate(at time: Date) -> String? {
        let counter = UInt64(time.timeIntervalSince1970 / period)
        let counterData = withUnsafeBytes(of: counter.bigEndian) { Data($0) }
        
        var hmac: Data
        switch algorithm {
        case .sha1:
            let key = SymmetricKey(data: secret)
            hmac = Data(HMAC<Insecure.SHA1>.authenticationCode(for: counterData, using: key))
        case .sha256:
            let key = SymmetricKey(data: secret)
            hmac = Data(HMAC<SHA256>.authenticationCode(for: counterData, using: key))
        case .sha512:
            let key = SymmetricKey(data: secret)
            hmac = Data(HMAC<SHA512>.authenticationCode(for: counterData, using: key))
        }

        let offset = Int(hmac.last! & 0x0f)
        let truncatedHMAC = hmac[offset..<offset+4]
        
        var code = truncatedHMAC.reduce(0) { ($0 << 8) | UInt32($1) }
        code &= 0x7fffffff
        code %= UInt32(pow(10, Float(digits)))
        
        return String(format: "%0\(digits)d", code)
    }
}
