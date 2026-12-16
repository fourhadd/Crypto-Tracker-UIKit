import UIKit

protocol CoinCellDelegate: AnyObject {
    func coinCellDidTapFavorite(_ cell: CoinCell)
}

final class CoinCell: UITableViewCell {
    static let reuseIdentifier = "CoinCell"

    weak var delegate: CoinCellDelegate?

    private let iconView = UIImageView()
    private let nameLabel = UILabel()
    private let symbolLabel = UILabel()
    private let priceLabel = UILabel()
    private let changeLabel = UILabel()
    private let favoriteButton = UIButton(type: .system)
    private var imageTask: URLSessionDataTask?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setUpViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageTask = nil
        iconView.image = nil
    }

    func configure(with coin: Coin, isFavorite: Bool) {
        nameLabel.text = coin.name
        symbolLabel.text = coin.symbol.uppercased()
        priceLabel.text = CoinFormatter.price(coin.currentPrice)
        changeLabel.text = CoinFormatter.percent(coin.priceChangePercentage24h)
        changeLabel.textColor = .forChange(coin.priceChangePercentage24h)

        favoriteButton.setImage(UIImage(systemName: isFavorite ? "star.fill" : "star"), for: .normal)
        favoriteButton.accessibilityLabel = isFavorite ? "Remove from favorites" : "Add to favorites"

        imageTask?.cancel()
        if let url = coin.image {
            imageTask = ImageLoader.shared.load(url) { [weak self] image in
                guard self?.nameLabel.text == coin.name else { return }
                self?.iconView.image = image
            }
        }
    }

    private func setUpViews() {
        iconView.contentMode = .scaleAspectFit
        nameLabel.font = .preferredFont(forTextStyle: .headline)
        symbolLabel.font = .preferredFont(forTextStyle: .subheadline)
        symbolLabel.textColor = .secondaryLabel
        priceLabel.font = .preferredFont(forTextStyle: .headline)
        changeLabel.font = .preferredFont(forTextStyle: .subheadline)
        for label in [nameLabel, symbolLabel, priceLabel, changeLabel] {
            label.adjustsFontForContentSizeCategory = true
        }
        priceLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        favoriteButton.tintColor = .systemYellow
        favoriteButton.addTarget(self, action: #selector(favoriteTapped), for: .touchUpInside)

        let nameStack = UIStackView(arrangedSubviews: [nameLabel, symbolLabel])
        nameStack.axis = .vertical
        nameStack.spacing = 2

        let priceStack = UIStackView(arrangedSubviews: [priceLabel, changeLabel])
        priceStack.axis = .vertical
        priceStack.alignment = .trailing
        priceStack.spacing = 2

        let row = UIStackView(arrangedSubviews: [iconView, nameStack, priceStack, favoriteButton])
        row.alignment = .center
        row.spacing = 12
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 36),
            iconView.heightAnchor.constraint(equalToConstant: 36),
            favoriteButton.widthAnchor.constraint(equalToConstant: 44),
            favoriteButton.heightAnchor.constraint(equalToConstant: 44),
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            row.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8)
        ])
    }

    @objc private func favoriteTapped() {
        delegate?.coinCellDidTapFavorite(self)
    }
}
