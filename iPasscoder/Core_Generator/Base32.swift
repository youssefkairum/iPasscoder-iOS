//
//  Base32.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/23/25.
//

import Foundation

// Base32 decoding function
func base32DecodeToData(_ string: String) -> Data? {
    let base32Chars = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567")
    let originalString = string.uppercased().replacingOccurrences(of: " ", with: "").padding(toLength: (string.count + 7) / 8 * 8, withPad: "=", startingAt: 0)
    
    var data = Data()
    var buffer: UInt64 = 0
    var bufferLength: Int = 0

    for char in originalString {
        guard let index = base32Chars.firstIndex(of: Character(String(char))) else {
            if char == "=" { continue }
            return nil
        }
        
        let value = UInt64(index)
        buffer = (buffer << 5) | value
        bufferLength += 5
        
        if bufferLength >= 8 {
            let shift = bufferLength - 8
            let byte = UInt8((buffer >> shift) & 0xFF)
            data.append(byte)
            bufferLength -= 8
        }
    }
    
    return data
}
