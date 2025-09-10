//
//  NetworkService.swift
//  WeatherApp
//
//  Created by Vitalii Novakovskyi on 31.08.2025.
//

import Foundation

protocol NetworkServiceProtocol {
    func fetchWeather(for city: String) async throws -> WeatherData
    func fetchForecast(for city: String) async throws -> ForecastData
}

enum APIError: Error {
    case invalidURL
    case requestFailed(Error)
    case decodingFailed
    case invalidResponse
}

class NetworkService: NetworkServiceProtocol {
    private let apiKey = "f374f851ecfdeb7ef206323ffbca71df"
    private let baseWeatherURL = "https://api.openweathermap.org/data/2.5/weather"
    private let baseForecastURL = "https://api.openweathermap.org/data/2.5/forecast"

    func fetchWeather(for city: String) async throws -> WeatherData {
        let urlString = "\(baseWeatherURL)?q=\(city)&appid=\(apiKey)&units=metric"
        guard let url = URL(string: urlString) else { throw APIError.invalidURL }
        return try await performRequest(url: url)
    }
    
    func fetchForecast(for city: String) async throws -> ForecastData {
        let urlString = "\(baseForecastURL)?q=\(city)&appid=\(apiKey)&units=metric"
        guard let url = URL(string: urlString) else { throw APIError.invalidURL }
        return try await performRequest(url: url)
    }
    
    private func performRequest<T: Codable>(url: URL) async throws -> T {
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw APIError.invalidResponse
            }
            let decodedData = try JSONDecoder().decode(T.self, from: data)
            return decodedData
        } catch {
            if error is DecodingError { throw APIError.decodingFailed }
            else { throw APIError.requestFailed(error) }
        }
    }
}
