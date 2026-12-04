//
//  SettingsViewController.swift
//  NurseryRhymes For Chilldren
//
//  Created by Code Assistant.
//

import UIKit
import SafariServices

final class SettingsViewController: UITableViewController {
    
    // MARK: - Data
    
    private let settingsItems = [
        ("Privacy Policy", "lock.shield.fill", "https://docs.google.com/document/d/e/2PACX-1vQTYKkveZpg2sKY7ORxWUBCj2REgbpAY6wH8gHOp-zMJv2uw8qo-kNkWuwq-vIYr8RndXK1J47nzT-B/pub"),
        ("Support", "questionmark.circle.fill", "https://sites.google.com/view/nurseryrhyme/home"),
        ("Share App", "square.and.arrow.up.fill", "https://apps.apple.com/in/app/nursery-rhymes-60-songs/id6757390639")
    ]
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Settings"
        
        let navBarAppearance = UINavigationBarAppearance()
        navBarAppearance.configureWithDefaultBackground()
        navigationController?.navigationBar.standardAppearance = navBarAppearance
        navigationController?.navigationBar.scrollEdgeAppearance = navBarAppearance
        
        // Add Close Button
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(closeTapped))
        
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
    }
    
    @objc private func closeTapped() {
        dismiss(animated: true, completion: nil)
    }
    
    // MARK: - Table view data source
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return settingsItems.count
    }
    
    // MARK: - Table view delegate
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let item = settingsItems[indexPath.row]
        
        var content = cell.defaultContentConfiguration()
        content.text = item.0
        content.image = UIImage(systemName: item.1)
        content.imageProperties.tintColor = AppTheme.Colors.accent
        
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        
        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = settingsItems[indexPath.row]
        
        guard let url = URL(string: item.2) else { return }
        
        if item.0 == "Share App" {
            // Share using simple text/url
            let textToShare = "Check out Nursery Rhymes for Children!"
            let activityVC = UIActivityViewController(activityItems: [textToShare, url], applicationActivities: nil)
            
            // For iPad popover support
            if let popoverController = activityVC.popoverPresentationController {
                if let cell = tableView.cellForRow(at: indexPath) {
                    popoverController.sourceView = cell
                    popoverController.sourceRect = cell.bounds
                }
            }
            
            present(activityVC, animated: true, completion: nil)
        } else {
            // Open Policy / Support in an in-app Safari browser
            let safariVC = SFSafariViewController(url: url)
            present(safariVC, animated: true, completion: nil)
        }
    }
}
