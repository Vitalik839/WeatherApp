//
//  NetworkService.swift
//  WeatherApp
//
//  Created by Vitalii Novakovskyi on 31.08.2025.
//

import Foundation

protocol NetworkServiceProtocol {
    func fetchWeather(for city: String) async throws -> WeatherData
}

enum APIError: Error {
    case invalidURL
    case requestFailed(Error)
    case decodingFailed
    case invalidResponse
}

class NetworkService: NetworkServiceProtocol {
    private let apiKey = "f374f851ecfdeb7ef206323ffbca71df"
    private let baseURL = "https://api.openweathermap.org/data/2.5/weather"

    func fetchWeather(for city: String) async throws -> WeatherData {
        guard let url = URL(string: "\(baseURL)?q=\(city)&appid=\(apiKey)&units=metric") else {
            throw APIError.invalidURL
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw APIError.invalidResponse
            }
            
            let weatherData = try JSONDecoder().decode(WeatherData.self, from: data)
            return weatherData
        } catch {
            if error is DecodingError {
                throw APIError.decodingFailed
            } else {
                throw APIError.requestFailed(error)
            }
        }
    }
}
