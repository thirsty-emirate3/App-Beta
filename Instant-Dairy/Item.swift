//
//  Item.swift
//  Instant-Dairy
//
//  Created by 須崎陽翔 on 2025/07/24.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
