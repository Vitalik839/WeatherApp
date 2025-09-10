//
//  Weather.swift
//  WeatherApp
//
//  Created by Vitalii Novakovskyi on 31.08.2025.
//

import Foundation

struct WeatherViewModel {
    let cityName: String
    let temperature: String
    let description: String
    let highTemp: String
    let lowTemp: String
    let iconName: String
    let windSpeed: String
    let humidity: String
}

protocol WeatherViewProtocol: AnyObject {
    func displayWeather(weather: WeatherViewModel)
    func showLoading()
    func hideLoading()
    func showError(title: String, message: String)
    func displayForecast(_ forecast: [DailyForecastViewModel])
}

protocol WeatherPresenterProtocol {
    func viewDidLoad()
    func search(for city: String)
}

// new
struct WeatherData: Codable {
    let name: String
    let main: MainInfo
    let weather: [WeatherInfo]
}

struct MainInfo: Codable {
    let temp: Double
    let temp_min: Double
    let temp_max: Double
    let humidity: Int
    let wind: Double
}

struct WeatherInfo: Codable {
    let description: String
    let icon: String
}

struct ForecastData: Codable {
    let list: [ForecastItem]
}

struct ForecastItem: Codable {
    let main: MainInfo
    let weather: [WeatherInfo]
    let dt_txt: String
    let wind: Double
    let pop: Double
}

struct DailyForecastViewModel {
    let dayOfWeek: String
    let iconName: String
    let highTemp: String
    let lowTemp: String
    let precipitationChance: String
}
