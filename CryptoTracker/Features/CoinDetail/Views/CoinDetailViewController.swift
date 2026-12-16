import UIKit

final class CoinDetailViewController: UIViewController {
    private let viewModel: CoinDetailViewModel

    init(viewModel: CoinDetailViewModel) {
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
        title = viewModel.title
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: nil, style: .plain, target: self, action: #selector(favoriteTapped)
        )
        updateFavoriteButton()
        setUpContent()
    }

    private func setUpContent() {
        let iconView = UIImageView()
        iconView.contentMode = .scaleAspectFit
        iconView.heightAnchor.constraint(equalToConstant: 80).isActive = true
        if let url = viewModel.imageURL {
            ImageLoader.shared.load(url) { [weak iconView] image in
                iconView?.image = image
            }
        }

        let priceLabel = makeLabel(viewModel.price, style: .largeTitle)
        priceLabel.textAlignment = .center
        let changeLabel = makeLabel(viewModel.change, style: .headline)
        changeLabel.textAlignment = .center
        changeLabel.textColor = .forChange(viewModel.changeValue)

        let stack = UIStackView(arrangedSubviews: [iconView, priceLabel, changeLabel])
        stack.axis = .vertical
        stack.spacing = 12
        stack.setCustomSpacing(32, after: changeLabel)
        viewModel.rows.forEach { stack.addArrangedSubview(makeRow($0)) }

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(stack)

        let content = scrollView.contentLayoutGuide
        let frame = scrollView.frameLayoutGuide
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            stack.widthAnchor.constraint(equalTo: frame.widthAnchor, constant: -40)
        ])
    }

    private func makeRow(_ row: CoinDetailViewModel.Row) -> UIView {
        let titleLabel = makeLabel(row.title, style: .body)
        titleLabel.textColor = .secondaryLabel
        let valueLabel = makeLabel(row.value, style: .headline)
        valueLabel.textAlignment = .right
        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.distribution = .equalSpacing
        return stack
    }

    private func makeLabel(_ text: String, style: UIFont.TextStyle) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        return label
    }

    private func updateFavoriteButton() {
        let isFavorite = viewModel.isFavorite
        let button = navigationItem.rightBarButtonItem
        button?.image = UIImage(systemName: isFavorite ? "star.fill" : "star")
        button?.accessibilityLabel = isFavorite ? "Remove from favorites" : "Add to favorites"
    }

    @objc private func favoriteTapped() {
        viewModel.toggleFavorite()
        updateFavoriteButton()
    }
}
