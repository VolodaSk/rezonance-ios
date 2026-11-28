import Foundation

struct Spectrum: Decodable {
    let fs: Double
    let df: Double
    let avg: Int
    let peaks: [[[Double]]]   // [osa][špička][frekvence Hz, amplituda mg]
    let x: [Double]
    let y: [Double]
    let z: [Double]
}

struct Live: Decodable {
    let x, y, z: Double       // průměr v g
    let rx, ry, rz: Double    // RMS v mg
}

struct DevStatus: Decodable {
    let fw: String
    let host: String
    let ip: String
    let ap: Bool
    let rssi: Int
    let mqtt: String
    let uptime: Int
    let heap: Int
    let reset: String
    let klipper: Bool
    let fs: Double
    let cal: Double
    let sleep: Int?
    let bat: Double?
    let batp: Int?
    let adxl: Bool
    let meas: Int
    let ovr: Int
    let log: [String]
}

struct ApiError: LocalizedError {
    let msg: String
    var errorDescription: String? { msg }
}

final class Api {
    static let shared = Api()
    var host: String { UserDefaults.standard.string(forKey: "host") ?? "192.168.0.30" }

    private lazy var session: URLSession = {
        let c = URLSessionConfiguration.default
        c.timeoutIntervalForRequest = 20
        return URLSession(configuration: c)
    }()

    private func url(_ path: String) -> URL? { URL(string: "http://\(host)\(path)") }

    func get<T: Decodable>(_ path: String, timeout: TimeInterval = 20) async throws -> T {
        try JSONDecoder().decode(T.self, from: try await raw(path, timeout: timeout))
    }

    func raw(_ path: String, method: String = "GET", timeout: TimeInterval = 20) async throws -> Data {
        guard let u = url(path) else { throw ApiError(msg: "Neplatná adresa zařízení") }
        var r = URLRequest(url: u)
        r.httpMethod = method
        r.timeoutInterval = timeout
        let (data, resp) = try await session.data(for: r)
        if let h = resp as? HTTPURLResponse, h.statusCode != 200 {
            let t = String(data: data, encoding: .utf8) ?? ""
            if h.statusCode == 409 { throw ApiError(msg: "Probíhá měření z Klipperu") }
            throw ApiError(msg: "HTTP \(h.statusCode) \(t)")
        }
        return data
    }

    func text(_ path: String, method: String = "POST", timeout: TimeInterval = 20) async throws -> String {
        String(data: try await raw(path, method: method, timeout: timeout), encoding: .utf8) ?? ""
    }
}
