//
//  FeedViewController.swift
//  BeReal
//
//  Created by shaun amoah on 9/29/25.
//

import UIKit
import ParseSwift

class FeedViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    private var posts = [Post]() {
        didSet {
            // Reload table view data on the main thread
            DispatchQueue.main.async { [weak self] in
                self?.tableView.reloadData()
            }
        }
    }
    
    // Pagination properties
    private let postsPerPage = 10
    private var currentPage = 0
    private var isLoadingMore = false
    private var hasMorePosts = true
    
    // Pull to refresh control
    private let refreshControl = UIRefreshControl()
    
    @IBAction func onLogoutTapped(_ sender: Any) {
        
        let alert = UIAlertController(title: "Log Out", message: "Are you sure you want to log out?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Log Out", style: .destructive) { _ in
            // Post logout notification
            NotificationCenter.default.post(name: Notification.Name("logout"), object: nil)
        })
        
        present(alert, animated: true)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.allowsSelection = false
        
        // Setup pull to refresh
        setupPullToRefresh()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // Query for posts
        queryPosts()
    }
    
    // MARK: - Pull to Refresh Setup
    private func setupPullToRefresh() {
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        refreshControl.tintColor = .systemBlue
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh feed")
        tableView.refreshControl = refreshControl
    }
    
    @objc private func handleRefresh() {
        // Reset pagination
        currentPage = 0
        hasMorePosts = true
        
        // Query fresh posts
        queryPosts(isPullToRefresh: true)
    }
    
    // MARK: - Query Posts
    private func queryPosts(isPullToRefresh: Bool = false) {
        // Don't load if already loading
        guard !isLoadingMore else { return }
        
        // Don't load if no more posts (unless pull to refresh)
        guard hasMorePosts || isPullToRefresh else { return }
        
        isLoadingMore = true
        
        // Calculate skip value for pagination
        let skip = isPullToRefresh ? 0 : currentPage * postsPerPage
        
        // Create a query to fetch Posts
        // Include the user property so we get the full user object
        // Sort by descending order based on created date
        // Add pagination with limit and skip
        let query = Post.query()
            .include("user")
            .order([.descending("createdAt")])
            .limit(postsPerPage)
            .skip(skip)
        
        // Fetch objects (posts) defined in query (async)
        query.find { [weak self] result in
            guard let self = self else { return }
            
            self.isLoadingMore = false
            
            // Stop refresh animation if pull to refresh
            if isPullToRefresh {
                DispatchQueue.main.async {
                    self.refreshControl.endRefreshing()
                }
            }
            
            switch result {
            case .success(let fetchedPosts):
                // Check if we got fewer posts than requested (means no more posts)
                if fetchedPosts.count < self.postsPerPage {
                    self.hasMorePosts = false
                }
                
                if isPullToRefresh {
                    // Replace all posts with fresh data
                    self.posts = fetchedPosts
                    self.currentPage = 1
                } else {
                    // Append to existing posts for infinite scroll
                    self.posts.append(contentsOf: fetchedPosts)
                    self.currentPage += 1
                }
                
            case .failure(let error):
                self.showAlert(description: error.localizedDescription)
            }
        }
    }
       
    
    private func showAlert(description: String? = nil) {
        let alertController = UIAlertController(
            title: "Error",
            message: description ?? "Unknown error occurred",
            preferredStyle: .alert
        )
        let action = UIAlertAction(title: "OK", style: .default)
        alertController.addAction(action)
        present(alertController, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension FeedViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return posts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "PostCell", for: indexPath) as? PostCell else {
            return UITableViewCell()
        }
        
        // Configure the cell with the post
        cell.configure(with: posts[indexPath.row])
        
        return cell
    }
}

// MARK: - UITableViewDelegate
extension FeedViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    // MARK: - Infinite Scroll
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        // Check if we're approaching the end of the list
        let lastRowIndex = posts.count - 1
        
        if indexPath.row == lastRowIndex && hasMorePosts && !isLoadingMore {
            // Load more posts
            queryPosts()
        }
    }
}
