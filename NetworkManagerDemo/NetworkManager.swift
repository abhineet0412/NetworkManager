//
//  NetworkManager.swift
//  NetworkManagerDemo
//
//  Created by Abhineet Chaturvedi on 15/04/26.
//

import Foundation

enum NetworkError: Error {
    case badURL
    case transport(TransportError)
    case httpResponse
    case httpStatusCode(Int)
    case decoding
    
    var userMessage: String {
        switch self {
        case .badURL: return "Invalid URL"
        case .transport(let transportError): return transportError.userMessage
        case .httpResponse: return "Invalid HTTP Response"
            
        case .httpStatusCode(let code):
            switch code {
            case 401: return "Your session has expired. Please sign in again."
            case 403: return "You don't have permission to do that."
            case 404: return "Resource not found."
            case 429: return "Too many requests, try again later."
            case 500...599: return "Server error."
            default: return "Something went wrong. Please try again later."
            }
        case .decoding:
            return "Failed to decode data"
        }
    
    }
        
}

enum TransportError: Error {
    case offline, timeout, dnsFailure, cannotFindHost, cannotConnectToHost, cancelled,tlsError
    case unknown
    
    init(urlError: URLError) {
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            self = .offline
            
        case .timedOut:
            self = .timeout
            
        case .dnsLookupFailed:
            self = .dnsFailure
        
        case .cannotConnectToHost:
            self = .cannotConnectToHost
            
        case .cannotFindHost:
            self = .cannotFindHost
            
        case .cancelled:
            self = .cancelled
            
        case .secureConnectionFailed, .serverCertificateUntrusted, .serverCertificateHasBadDate:
            self = .tlsError
            
        default:
            self = .unknown
        }
    }
    
    var userMessage: String {
        switch self {
            
        case .offline:
            return "You appear to be offline. Check your internet connection and try again."
        case .timeout:
            return "The request timed out. Try again."
        case .dnsFailure, .cannotFindHost, .cannotConnectToHost, .tlsError:
            return "We can't reach the server right now. Please try again later."
        case .cancelled:
            return "The request was cancelled."
        case .unknown:
            return "A network error occurred. Please try again."
        }
    }
    
}


class NetworkManager {
    static let shared = NetworkManager()
    private init() {}
    
    func fetchAndDecodeJson<T: Decodable>(
        from url: String, configureDecoder: ((JSONDecoder) -> ())? = nil) async throws -> T {
        guard let url = URL(string: url) else {
            print("invalid url")
            throw NetworkError.badURL
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse else {
                print("Network Error: Response was not HTTPURLResponse")
                throw NetworkError.httpResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                print("Http error: status code \(httpResponse.statusCode)")
                throw NetworkError.httpStatusCode(httpResponse.statusCode)
            }
            do {
                let decoder = JSONDecoder()
                configureDecoder?(decoder)
                return try decoder.decode(T.self, from: data)
            } catch {
                print("Decoding Error: \(error.localizedDescription)")
                if let decodingErr = error as? DecodingError {
                    let errorRes = decodingError(error: decodingErr)
                    print("Decoding Error: \(errorRes)")
                }
                throw NetworkError.decoding
            }
            
        
        } catch let networkError as NetworkError {
            throw networkError
        } catch let urlError as URLError {
            throw NetworkError.transport(TransportError(urlError: urlError))
        }
            
            
            catch {
            print("Request error \(error.localizedDescription)")
                throw NetworkError.transport(.unknown)
        }
        
        
    }
    
    func decodingError(error: DecodingError) -> String {
        switch error {
        case .valueNotFound(let type, let context):
            return "Decoding Error: value not found for type \(type) – \(context)"
        case .typeMismatch(let type, let context):
            return "Decoding Error: type mismatch for type \(type) – \(context)"
        case .dataCorrupted(let context):
            return "Decoding Error: data corrupted – \(context)"
        case .keyNotFound(let key, let context):
            return "Decoding Error: key not found: \(key) – \(context)"
        @unknown default:
            return "Decoding Error: unknown"
        }
            
    }
    
    
}
