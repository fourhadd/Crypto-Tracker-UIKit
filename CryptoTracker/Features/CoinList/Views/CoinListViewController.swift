import UIKit

final class CoinListViewController: UIViewController {
    private let viewModel: CoinListViewModel
    private let tableView = UITableView()
    private let refreshControl = UIRefreshControl()
    private let filterControl = UISegmentedControl(items: ["All", "Favorites"])

    init(viewModel: CoinListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setUpNavigation()
        setUpTableView()
        bindViewModel()
        viewModel.load()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let selected = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selected, animated: animated)
        }
        if viewModel.hasData {
            viewModel.refreshFavorites()
            reload()
        }
    }

    private func setUpNavigation() {
        title = "Crypto Tracker"
        navigationItem.backButtonTitle = "Coins"

        filterControl.selectedSegmentIndex = 0
        filterControl.addTarget(self, action: #selector(filterChanged), for: .valueChanged)
        navigationItem.titleView = filterControl

        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search by name or symbol"
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    private func setUpTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CoinCell.self, forCellReuseIdentifier: CoinCell.reuseIdentifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 64
        tableView.keyboardDismissMode = .onDrag
        refreshControl.addTarget(self, action: #selector(pulledToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl

        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
    }

    private func render(_ state: CoinListViewModel.State) {
        switch state {
        case .loading:
            if !viewModel.hasData {
                contentUnavailableConfiguration = UIContentUnavailableConfiguration.loading()
            }
        case .loaded:
            refreshControl.endRefreshing()
            reload()
        case .failed(let message):
            refreshControl.endRefreshing()
            showError(message)
        }
    }

    private func reload() {
        tableView.reloadData()
        guard viewModel.hasData, viewModel.visibleCoins.isEmpty else {
            contentUnavailableConfiguration = nil
            return
        }
        if viewModel.searchText.isEmpty {
            var empty = UIContentUnavailableConfiguration.empty()
            empty.image = UIImage(systemName: "star")
            empty.text = "No Favorites Yet"
            empty.secondaryText = "Tap the star next to a coin to add it here."
            contentUnavailableConfiguration = empty
        } else {
            contentUnavailableConfiguration = UIContentUnavailableConfiguration.search()
        }
    }

    private func showError(_ message: String) {
        if viewModel.hasData {
            let alert = UIAlertController(title: "Refresh Failed", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            (navigationController ?? self).present(alert, animated: true)
            return
        }
        var configuration = UIContentUnavailableConfiguration.empty()
        configuration.image = UIImage(systemName: "wifi.exclamationmark")
        configuration.text = "Could Not Load Coins"
        configuration.secondaryText = message
        configuration.button = .borderedProminent()
        configuration.button.title = "Try Again"
        configuration.buttonProperties.primaryAction = UIAction { [weak self] _ in
            self?.viewModel.load()
        }
        contentUnavailableConfiguration = configuration
    }

    @objc private func pulledToRefresh() {
        viewModel.load()
    }

    @objc private func filterChanged() {
        viewModel.showsFavoritesOnly = filterControl.selectedSegmentIndex == 1
        if viewModel.hasData { reload() }
    }
}

extension CoinListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.visibleCoins.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CoinCell.reuseIdentifier, for: indexPath
        ) as? CoinCell else {
            return UITableViewCell()
        }
        let coin = viewModel.visibleCoins[indexPath.row]
        cell.configure(with: coin, isFavorite: viewModel.isFavorite(coin))
        cell.delegate = self
        return cell
    }
}

extension CoinListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let coin = viewModel.visibleCoins[indexPath.row]
        let detail = CoinDetailViewController(viewModel: viewModel.makeDetailViewModel(for: coin))
        navigationController?.pushViewController(detail, animated: true)
    }
}

extension CoinListViewController: CoinCellDelegate {
    func coinCellDidTapFavorite(_ cell: CoinCell) {
        guard let indexPath = tableView.indexPath(for: cell) else { return }
        viewModel.toggleFavorite(viewModel.visibleCoins[indexPath.row])
        reload()
    }
}

extension CoinListViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        viewModel.searchText = searchController.searchBar.text ?? ""
        if viewModel.hasData { reload() }
    }
}
