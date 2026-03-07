//
//  AppTheme.swift
//  NurseryRhymes For Chilldren
//
//  Created by Sibin on 14/01/26.
//

import UIKit

struct AppTheme {
    
    // MARK: - Colors
    
    struct Colors {
        static let background = UIColor(red: 0.98, green: 0.98, blue: 0.99, alpha: 1.0)
        
        static let pastelPink = UIColor(red: 1.00, green: 0.85, blue: 0.86, alpha: 1.0)
        static let pastelBlue = UIColor(red: 0.85, green: 0.92, blue: 1.00, alpha: 1.0)
        static let pastelGreen = UIColor(red: 0.85, green: 0.96, blue: 0.89, alpha: 1.0)
        static let pastelYellow = UIColor(red: 1.00, green: 0.98, blue: 0.85, alpha: 1.0)
        static let pastelPurple = UIColor(red: 0.92, green: 0.88, blue: 0.98, alpha: 1.0)
        static let pastelOrange = UIColor(red: 1.00, green: 0.90, blue: 0.80, alpha: 1.0)
        
        static let primaryText = UIColor(red: 0.20, green: 0.20, blue: 0.25, alpha: 1.0)
        static let secondaryText = UIColor(red: 0.40, green: 0.40, blue: 0.45, alpha: 1.0)
        
        static let accent = UIColor(red: 1.00, green: 0.40, blue: 0.50, alpha: 1.0) // Vibrant pink/red for buttons
        
        static let palette: [UIColor] = [
            pastelPink, pastelBlue, pastelGreen, pastelYellow, pastelPurple, pastelOrange
        ]
        
        static func randomPastel() -> UIColor {
            return palette.randomElement() ?? pastelPink
        }
        
        static func pastel(for index: Int) -> UIColor {
            return palette[index % palette.count]
        }
    }
    
    // MARK: - Typography
    
    struct Fonts {
        static func rounded(ofSize size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
            if let descriptor = UIFont.systemFont(ofSize: size, weight: weight).fontDescriptor.withDesign(.rounded) {
                return UIFont(descriptor: descriptor, size: size)
            }
            return UIFont.systemFont(ofSize: size, weight: weight)
        }
    }
}
