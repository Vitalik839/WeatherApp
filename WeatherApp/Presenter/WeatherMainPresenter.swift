//
//  WeatherMainPresenter.swift
//  WeatherApp
//
//  Created by Vitalii Novakovskyi on 31.08.2025.
//

import Foundation

class WeatherMainPresenter: WeatherPresenterProtocol {
    weak var view: WeatherViewProtocol?
    private let networkService: NetworkServiceProtocol

    init(view: WeatherViewProtocol, networkService: NetworkServiceProtocol = NetworkService()) {
        self.view = view
        self.networkService = networkService
    }

    func viewDidLoad() {
        search(for: "Kyiv")
    }
    
    func search(for city: String) {
        view?.showLoading()

        Task {
            do {
                let weatherData = try await networkService.fetchWeather(for: city)
                let viewModel = map(data: weatherData)
                
                await MainActor.run {
                    view?.hideLoading()
                    view?.displayWeather(weather: viewModel)
                }
            } catch {
                let errorMessage: String
                if let apiError = error as? APIError {
                    switch apiError {
                    case .invalidResponse:
                        errorMessage = "City not found. Please check the spelling."
                    default:
                        errorMessage = "Could not load data. Please try again later."
                    }
                } else {
                    errorMessage = error.localizedDescription
                }
                
                await MainActor.run {
                    view?.hideLoading()
                    view?.showError(title: "Error", message: errorMessage)
                }
            }
        }
    }
    
    private func map(data: WeatherData) -> WeatherViewModel {
        return WeatherViewModel(
            cityName: data.name,
            temperature: "\(Int(data.main.temp.rounded()))°",
            description: data.weather.first?.description.capitalized ?? "No description",
            highTemp: "H: \(Int(data.main.temp_max.rounded()))°",
            lowTemp: "L: \(Int(data.main.temp_min.rounded()))°",
            iconName: systemIconName(for: data.weather.first?.icon ?? "")
        )
    }
    
    private func systemIconName(for iconCode: String) -> String {
        switch iconCode {
        case "01d": return "sun.max.fill"
        case "01n": return "moon.fill"
        case "02d": return "cloud.sun.fill"
        case "02n": return "cloud.moon.fill"
        case "03d", "03n", "04d", "04n": return "cloud.fill"
        case "09d", "09n": return "cloud.drizzle.fill"
        case "10d", "10n": return "cloud.rain.fill"
        case "11d", "11n": return "cloud.bolt.fill"
        case "13d", "13n": return "snow"
        case "50d", "50n": return "cloud.fog.fill"
        default: return "questionmark.circle"
        }
    }
}
