//
//  CurrencyType.swift
//  CryptoTracker
//
//  Created by Maxwell Stein on 11/25/17.
//  Copyright © 2017 Maxwell Stein. All rights reserved.
//

import UIKit
import os

/// Logs errors, which you can read in Xcode or the Console app
private let logger = Logger(subsystem: "com.maxstein.CryptoTracker", category: "Prices")

enum CurrencyType: String {
    case btc = "btc-bitcoin",
    eth = "eth-ethereum",
    ltc = "ltc-litecoin",
    xrp = "xrp-xrp",
    xmr = "xmr-monero",
    neo = "neo-neo"
    
    var apiURL: URL? {
        let apiString = "https://api.coinpaprika.com/v1/tickers/" + rawValue
        return URL(string: apiString)
    }
    
    var name: String {
        switch self {
        case .btc:
            return "Bitcoin"
        case .eth:
            return "Ethereum"
        case .ltc:
            return "Litecoin"
        case .xrp:
            return "Ripple"
        case .xmr:
            return "Monero"
        case .neo:
            return "NEO"
        }
    }
    
    var image: UIImage {
        switch self {
        case .btc:
            return #imageLiteral(resourceName: "Bitcoin")
        case .eth:
            return #imageLiteral(resourceName: "Ethereum")
        case .ltc:
            return #imageLiteral(resourceName: "Litecoin")
        case .xrp:
            return #imageLiteral(resourceName: "Ripple")
        case .xmr:
            return #imageLiteral(resourceName: "Monero")
        case .neo:
            return #imageLiteral(resourceName: "NEO")
        }
    }
    
    /// Performs a GET request on a currency to gets its value back as an NSNumber
    ///
    /// - Parameters:
    ///   - completion: Returns the value as an NSNumber, or nil in the case of failure
    func requestValue(completion: @escaping (_ value: NSNumber?) -> Void) {
        guard let apiURL = apiURL else {
            // If we couldn't serialize the JSON set the value in the completion as nil and log the error
            completion(nil)
            logger.error("URL Invalid")
            return
        }
        let request = URLSession.shared.dataTask(with: apiURL) { (data, response, error) in
            // Unwrap the data and make sure that an error wasn't returned
            guard let data = data, error == nil else {
                // If an error was returned set the value in the completion as nil and log the error
                completion(nil)
                logger.error("\(error?.localizedDescription ?? "Unknown error", privacy: .public)")
                return
            }
            
            do {
                // Unwrap the JSON dictionary and read the price in USD, which is inside "quotes" and then "USD"
                guard let json = try JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String: Any],
                    let quotes = json["quotes"] as? [String: Any],
                    let usd = quotes["USD"] as? [String: Any],
                    let value = usd["price"] as? NSNumber else {
                        completion(nil)
                        return
                }
                completion(value)
            } catch  {
                // If we couldn't serialize the JSON set the value in the completion as nil and log the error
                completion(nil)
                logger.error("\(error.localizedDescription, privacy: .public)")
            }
        }
        
        request.resume()
    }
}

