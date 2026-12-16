import Foundation

enum APIError: Error, Equatable {
    case invalidURL
    case noConnection
    case rateLimited
    case badStatus(Int)
    case decoding

    var message: String {
        switch self {
        case .invalidURL: return "The request address is invalid."
        case .noConnection: return "Could not reach the server. Check your connection."
        case .rateLimited: return "Too many requests. Please wait a minute and try again."
        case .badStatus(let code): return "The server returned an error (\(code))."
        case .decoding: return "The server sent data the app could not read."
        }
    }
}
