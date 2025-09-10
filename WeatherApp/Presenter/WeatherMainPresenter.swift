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
                async let weatherData = networkService.fetchWeather(for: city)
                async let forecastData = networkService.fetchForecast(for: city)

                let (current, forecast) = try await (weatherData, forecastData)
                
                let weatherViewModel = map(data: current)
                let forecastViewModel = processForecast(items: forecast.list)
                
                // Оновлюємо UI в головному потоці
                await MainActor.run {
                    view?.hideLoading()
                    view?.displayWeather(weather: weatherViewModel)
                    view?.displayForecast(forecastViewModel)
                }
            } catch {
                let errorMessage = "City not found or network error. Please try again."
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
            iconName: systemIconName(for: data.weather.first?.icon ?? ""),
            windSpeed: "\(Int(data.main.wind.rounded())) m/s",
            humidity: "\(data.main.humidity)%"
        )
    }
    
    private func processForecast(items: [ForecastItem]) -> [DailyForecastViewModel] {
        var groupedByDay: [String: [ForecastItem]] = [:]
        
        for item in items {
            let dayKey = String(item.dt_txt.prefix(10))
            if groupedByDay[dayKey] == nil {
                groupedByDay[dayKey] = []
            }
            groupedByDay[dayKey]?.append(item)
        }
        
        var dailyForecasts: [DailyForecastViewModel] = []
        let sortedKeys = groupedByDay.keys.sorted()
        
        for key in sortedKeys {
            guard let dayItems = groupedByDay[key], !dayItems.isEmpty else { continue }
            
            let highTemp = dayItems.map { $0.main.temp_max }.max() ?? 0
            let lowTemp = dayItems.map { $0.main.temp_min }.min() ?? 0
            let maxPop = dayItems.map { $0.pop }.max() ?? 0
            let precipitationChance = Int(maxPop * 100)
            
            let middayItem = dayItems.first { $0.dt_txt.contains("12:00:00") } ?? dayItems.first!
            let iconCode = middayItem.weather.first?.icon ?? ""
            
            let forecastVM = DailyForecastViewModel(
                dayOfWeek: formatDay(from: key),
                iconName: systemIconName(for: iconCode),
                highTemp: "\(Int(highTemp.rounded()))°",
                lowTemp: "\(Int(lowTemp.rounded()))°",
                precipitationChance: "\(precipitationChance)%"
            )
            dailyForecasts.append(forecastVM)
        }
        
        return dailyForecasts
    }
    
    private func formatDay(from dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: dateString) else { return "" }
        
        formatter.dateFormat = "EEEE" // "EEEE" дає повну назву дня, напр. "Tuesday"
        return formatter.string(from: date)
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
