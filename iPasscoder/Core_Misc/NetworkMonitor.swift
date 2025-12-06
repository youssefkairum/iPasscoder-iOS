//
//  NetworkMonitor.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/26/25.
//


//
//  NetworkMonitor.swift
//  iPasscoder
//
//  Created by Youssef Keram on 9/26/25.
//

import Foundation
import Network

@MainActor
class NetworkMonitor: ObservableObject {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")

    @Published var isConnected = true

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
            }
        }
        monitor.start(queue: queue)
    }
}