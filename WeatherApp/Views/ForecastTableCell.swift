//
//  ForecastTableCell.swift
//  WeatherApp
//
//  Created by Vitalii Novakovskyi on 09.09.2025.
//

import Foundation
import UIKit

class ForecastTableCell: UITableViewCell {
    static let identifier = "ForecastTableViewCell"

    private let dayLabel = UILabel()
    private let iconImageView = UIImageView()
    private let highTempLabel = UILabel()
    private let lowTempLabel = UILabel()
    private let precipitationIcon = UIImageView()
    private let precipitationLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupCell() {
        backgroundColor = .clear
        
        dayLabel.textColor = .white
        highTempLabel.textColor = .white
        lowTempLabel.textColor = .white
        
        [dayLabel, iconImageView, precipitationIcon, precipitationLabel, highTempLabel, lowTempLabel].forEach { view in
            view.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview(view)
        }
        
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = .white
        
        precipitationIcon.image = UIImage(systemName: "drop.fill")
        precipitationIcon.tintColor = .white.withAlphaComponent(0.8)
        
        dayLabel.font = .systemFont(ofSize: 18, weight: .medium)
        precipitationLabel.font = .systemFont(ofSize: 14, weight: .regular)
        highTempLabel.font = .systemFont(ofSize: 18, weight: .medium)
        lowTempLabel.font = .systemFont(ofSize: 18, weight: .light)
        
        NSLayoutConstraint.activate([
            dayLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            dayLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            dayLabel.widthAnchor.constraint(equalToConstant: 100),
            
            iconImageView.leadingAnchor.constraint(equalTo: dayLabel.trailingAnchor, constant: 16),
            iconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconImageView.heightAnchor.constraint(equalToConstant: 30),
            
            precipitationIcon.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 16),
            precipitationIcon.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            precipitationLabel.leadingAnchor.constraint(equalTo: precipitationIcon.trailingAnchor, constant: 4),
            precipitationLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            highTempLabel.trailingAnchor.constraint(equalTo: lowTempLabel.leadingAnchor, constant: -12),
            highTempLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            lowTempLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            lowTempLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
        ])
    }

    func configure(with viewModel: DailyForecastViewModel) {
        dayLabel.text = viewModel.dayOfWeek
        iconImageView.image = UIImage(systemName: viewModel.iconName)
        precipitationLabel.text = viewModel.precipitationChance
        highTempLabel.text = viewModel.highTemp
        lowTempLabel.text = viewModel.lowTemp
        
        precipitationIcon.isHidden = viewModel.precipitationChance == "0%"
    }
}
