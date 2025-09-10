//
//  ViewController.swift
//  WeatherApp
//
//  Created by Vitalii Novakovskyi on 31.08.2025.
//

import UIKit

class WeatherMainViewController: UIViewController {
    var presenter: WeatherPresenterProtocol!
    private var dailyForecasts: [DailyForecastViewModel] = []
    private let windLabel = UILabel()
    private let humidityLabel = UILabel()
    
    private let searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.translatesAutoresizingMaskIntoConstraints = false
        sb.placeholder = "Enter city name"
        sb.searchBarStyle = .minimal
        sb.barStyle = .black
        return sb
    }()
    
    private let forecastTableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorColor = UIColor.white.withAlphaComponent(0.5)
        tableView.allowsSelection = false
        return tableView
    }()
    
    private let backgroundView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0).cgColor,
            UIColor(red: 0.5, green: 0.8, blue: 1.0, alpha: 1.0).cgColor
        ]
        layer.startPoint = CGPoint(x: 0.5, y: 0)
        layer.endPoint = CGPoint(x: 0.5, y: 1)
        return layer
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let mainStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.alignment = .center
        stackView.alpha = 0
        return stackView
    }()

    private let cityNameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 36, weight: .regular)
        label.textColor = .white
        return label
    }()
    
    private let temperatureLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 96, weight: .thin)
        label.textColor = .white
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .medium)
        label.textColor = .white
        return label
    }()
    
    private let weatherIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .white
        let config = UIImage.SymbolConfiguration(pointSize: 60, weight: .bold)
        imageView.preferredSymbolConfiguration = config
        imageView.layer.shadowColor = UIColor.black.withAlphaComponent(0.3).cgColor
        imageView.layer.shadowOffset = CGSize(width: 0, height: 5)
        imageView.layer.shadowRadius = 10
        imageView.layer.shadowOpacity = 1
        return imageView
    }()

    private let highLowTempLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .medium)
        label.textColor = .white
        return label
    }()

    private let detailsStackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.spacing = 24
        stack.alignment = .center
        return stack
    }()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        presenter = WeatherMainPresenter(view: self)
        
        setupDelegates()
        setupUI()
        presenter.viewDidLoad()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = backgroundView.bounds
    }
    
    private func setupDelegates() {
        searchBar.delegate = self
        forecastTableView.delegate = self
        forecastTableView.dataSource = self
        forecastTableView.register(ForecastTableCell.self, forCellReuseIdentifier: ForecastTableCell.identifier)
    }
    
    private func setupUI() {
        view.addSubview(backgroundView)
        backgroundView.layer.addSublayer(gradientLayer)
        
        let windIcon = createDetailsIcon(systemName: "wind")
        let humidityIcon = createDetailsIcon(systemName: "drop.fill")
        
        let windStack = createDetailsItem(icon: windIcon, label: windLabel)
        let humidityStack = createDetailsItem(icon: humidityIcon, label: humidityLabel)
        
        detailsStackView.addArrangedSubview(windStack)
        detailsStackView.addArrangedSubview(humidityStack)
        
        // Додаємо новий стек у головний стек
        mainStackView.addArrangedSubview(cityNameLabel)
        mainStackView.addArrangedSubview(temperatureLabel)
        mainStackView.addArrangedSubview(weatherIconImageView)
        mainStackView.addArrangedSubview(descriptionLabel)
        mainStackView.addArrangedSubview(highLowTempLabel)
        mainStackView.addArrangedSubview(detailsStackView)
        mainStackView.setCustomSpacing(20, after: highLowTempLabel)
        
        view.addSubview(searchBar)
        view.addSubview(mainStackView)
        view.addSubview(forecastTableView)
        view.addSubview(activityIndicator)
        
        // Оновлені constraints
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            
            // Прив'язуємо блок з поточною погодою ближче до верху
            mainStackView.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            mainStackView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 20),
            
            forecastTableView.topAnchor.constraint(equalTo: mainStackView.bottomAnchor, constant: 30),
            forecastTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            forecastTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            forecastTableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func createDetailsIcon(systemName: String) -> UIImageView {
        let imageView = UIImageView(image: UIImage(systemName: systemName))
        imageView.tintColor = .white.withAlphaComponent(0.8)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }
    
    private func createDetailsItem(icon: UIImageView, label: UILabel) -> UIStackView {
        label.textColor = .white
        label.font = .systemFont(ofSize: 16, weight: .medium)
        
        let stack = UIStackView(arrangedSubviews: [icon, label])
        stack.spacing = 8
        stack.axis = .horizontal
        stack.alignment = .center
        return stack
    }
}


extension WeatherMainViewController: WeatherViewProtocol {
    func displayWeather(weather: WeatherViewModel) {
        DispatchQueue.main.async {
            self.cityNameLabel.text = weather.cityName
            self.temperatureLabel.text = weather.temperature
            self.descriptionLabel.text = weather.description
            self.highLowTempLabel.text = "\(weather.highTemp)   \(weather.lowTemp)"
            self.weatherIconImageView.image = UIImage(systemName: weather.iconName)
            self.windLabel.text = weather.windSpeed
            self.humidityLabel.text = weather.humidity
            
            UIView.animate(withDuration: 0.5) {
                self.mainStackView.alpha = 1
            }
        }
    }
    
    func showLoading() {
        DispatchQueue.main.async {
            self.activityIndicator.startAnimating()
            self.mainStackView.alpha = 0
        }
    }
    
    func displayForecast(_ forecast: [DailyForecastViewModel]) {
        self.dailyForecasts = forecast
        DispatchQueue.main.async {
            self.forecastTableView.reloadData()
        }
    }
    
    func hideLoading() {
        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
        }
    }
    
    func showError(title: String, message: String) {
        DispatchQueue.main.async {
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
        }
    }
}

extension WeatherMainViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let city = searchBar.text, !city.isEmpty else { return }

        presenter.search(for: city)

        searchBar.resignFirstResponder()
    }
}

extension WeatherMainViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dailyForecasts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ForecastTableCell.identifier, for: indexPath) as? ForecastTableCell else {
            return UITableViewCell()
        }
        let forecast = dailyForecasts[indexPath.row]
        cell.configure(with: forecast)
        return cell
    }
}

#Preview {
    WeatherMainViewController()
}
