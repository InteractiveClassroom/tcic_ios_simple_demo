//
//  TCICFeedbackDialogViewController.swift
//  tcic_ios_simple_demo
//

import UIKit

private enum FeedbackRating: Int, CaseIterable {
    case one = 1
    case two
    case three
    case four
    case five

    var title: String {
        switch self {
        case .one:
            return "非常不满意"
        case .two:
            return "不太满意"
        case .three:
            return "一般"
        case .four:
            return "满意"
        case .five:
            return "非常满意"
        }
    }
}

final class TCICFeedbackDialogViewController: UIViewController, UITextViewDelegate {
    private enum Layout {
        static let maxCharacters = 200
        static let cardInset: CGFloat = 32
        static let cardCornerRadius: CGFloat = 24
    }

    private let context: HeaderMorePanelContext
    private let dimmingView = UIControl()
    private let cardView = UIView()
    private let ratingTitleLabel = UILabel()
    private let textView = UITextView()
    private let placeholderLabel = UILabel()
    private let countLabel = UILabel()
    private var starButtons: [UIButton] = []
    private var selectedRating: FeedbackRating = .five

    init(context: HeaderMorePanelContext) {
        self.context = context
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupDimmingView()
        setupCardView()
        setupHeader()
        setupRatingView()
        setupInputView()
        setupSubmitButton()
        updateRatingUI()
        updateCountLabel()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateIn()
    }

    private func setupDimmingView() {
        view.backgroundColor = .clear
        dimmingView.translatesAutoresizingMaskIntoConstraints = false
        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.28)
        dimmingView.alpha = 0
        dimmingView.addTarget(self, action: #selector(closeDialog), for: .touchUpInside)
        view.addSubview(dimmingView)

        NSLayoutConstraint.activate([
            dimmingView.topAnchor.constraint(equalTo: view.topAnchor),
            dimmingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimmingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimmingView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupCardView() {
        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = Layout.cardCornerRadius
        cardView.alpha = 0
        cardView.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
        view.addSubview(cardView)

        NSLayoutConstraint.activate([
            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Layout.cardInset),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Layout.cardInset),
            cardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            cardView.heightAnchor.constraint(equalToConstant: 360)
        ])
    }

    private func setupHeader() {
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "这节课有收获吗？说说你的感受吧~"
        titleLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        titleLabel.textColor = UIColor(red: 0.16, green: 0.16, blue: 0.19, alpha: 1)
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .center

        let closeButton = UIButton(type: .system)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.tintColor = UIColor(red: 0.45, green: 0.47, blue: 0.53, alpha: 1)
        closeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        closeButton.addTarget(self, action: #selector(closeDialog), for: .touchUpInside)

        cardView.addSubview(titleLabel)
        cardView.addSubview(closeButton)

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 14),
            closeButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -14),
            closeButton.widthAnchor.constraint(equalToConstant: 28),
            closeButton.heightAnchor.constraint(equalToConstant: 28),
            titleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24)
        ])
    }

    private func setupRatingView() {
        let starsStackView = UIStackView()
        starsStackView.translatesAutoresizingMaskIntoConstraints = false
        starsStackView.axis = .horizontal
        starsStackView.spacing = 8
        starsStackView.distribution = .fillEqually

        FeedbackRating.allCases.forEach { rating in
            let button = UIButton(type: .system)
            button.tag = rating.rawValue
            button.tintColor = UIColor(red: 1.0, green: 0.42, blue: 0.39, alpha: 1)
            button.setImage(UIImage(systemName: "star.fill"), for: .normal)
            button.addTarget(self, action: #selector(handleRatingTap(_:)), for: .touchUpInside)
            starButtons.append(button)
            starsStackView.addArrangedSubview(button)
        }

        ratingTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        ratingTitleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        ratingTitleLabel.textColor = UIColor(red: 1.0, green: 0.42, blue: 0.39, alpha: 1)
        ratingTitleLabel.textAlignment = .right

        cardView.addSubview(starsStackView)
        cardView.addSubview(ratingTitleLabel)

        NSLayoutConstraint.activate([
            starsStackView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 96),
            starsStackView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 28),
            starsStackView.widthAnchor.constraint(equalToConstant: 170),
            starsStackView.heightAnchor.constraint(equalToConstant: 28),
            ratingTitleLabel.centerYAnchor.constraint(equalTo: starsStackView.centerYAnchor),
            ratingTitleLabel.leadingAnchor.constraint(equalTo: starsStackView.trailingAnchor, constant: 10),
            ratingTitleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -28)
        ])
    }

    private func setupInputView() {
        let inputContainer = UIView()
        inputContainer.translatesAutoresizingMaskIntoConstraints = false
        inputContainer.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 0.99, alpha: 1)
        inputContainer.layer.cornerRadius = 16

        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.delegate = self
        textView.backgroundColor = .clear
        textView.font = .systemFont(ofSize: 15)
        textView.textColor = UIColor(red: 0.19, green: 0.20, blue: 0.24, alpha: 1)

        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.text = "说说你对这堂课的感受吧"
        placeholderLabel.font = .systemFont(ofSize: 15)
        placeholderLabel.textColor = UIColor(red: 0.67, green: 0.69, blue: 0.75, alpha: 1)

        countLabel.translatesAutoresizingMaskIntoConstraints = false
        countLabel.font = .systemFont(ofSize: 13, weight: .medium)
        countLabel.textColor = UIColor(red: 0.67, green: 0.69, blue: 0.75, alpha: 1)

        cardView.addSubview(inputContainer)
        inputContainer.addSubview(textView)
        inputContainer.addSubview(placeholderLabel)
        inputContainer.addSubview(countLabel)

        NSLayoutConstraint.activate([
            inputContainer.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 140),
            inputContainer.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            inputContainer.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            inputContainer.heightAnchor.constraint(equalToConstant: 124),
            textView.topAnchor.constraint(equalTo: inputContainer.topAnchor, constant: 12),
            textView.leadingAnchor.constraint(equalTo: inputContainer.leadingAnchor, constant: 12),
            textView.trailingAnchor.constraint(equalTo: inputContainer.trailingAnchor, constant: -12),
            textView.bottomAnchor.constraint(equalTo: inputContainer.bottomAnchor, constant: -30),
            placeholderLabel.topAnchor.constraint(equalTo: textView.topAnchor, constant: 2),
            placeholderLabel.leadingAnchor.constraint(equalTo: textView.leadingAnchor, constant: 4),
            countLabel.trailingAnchor.constraint(equalTo: inputContainer.trailingAnchor, constant: -14),
            countLabel.bottomAnchor.constraint(equalTo: inputContainer.bottomAnchor, constant: -12)
        ])
    }

    private func setupSubmitButton() {
        let submitButton = UIButton(type: .system)
        submitButton.translatesAutoresizingMaskIntoConstraints = false
        submitButton.setTitle("提交评价", for: .normal)
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        submitButton.backgroundColor = UIColor(red: 1.0, green: 0.42, blue: 0.39, alpha: 1)
        submitButton.layer.cornerRadius = 14
        submitButton.addTarget(self, action: #selector(handleSubmit), for: .touchUpInside)
        cardView.addSubview(submitButton)

        NSLayoutConstraint.activate([
            submitButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 28),
            submitButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -28),
            submitButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -24),
            submitButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }

    @objc private func handleRatingTap(_ sender: UIButton) {
        guard let rating = FeedbackRating(rawValue: sender.tag) else {
            return
        }
        selectedRating = rating
        updateRatingUI()
    }

    @objc private func handleSubmit() {
        let message = textView.text?.isEmpty == false
            ? "感谢反馈，我们已收到你对课堂 \(context.roomId) 的评价。"
            : "感谢反馈，你对课堂 \(context.roomId) 的评分已提交。"
        let presenter = presentingViewController

        dismissDialog {
            presenter?.presentAlert(
                title: "提交成功",
                message: message
            )
        }
    }

    @objc private func closeDialog() {
        dismissDialog(completion: nil)
    }

    func textViewDidChange(_ textView: UITextView) {
        let count = textView.text.count
        if count > Layout.maxCharacters {
            textView.text = String(textView.text.prefix(Layout.maxCharacters))
        }
        placeholderLabel.isHidden = !textView.text.isEmpty
        updateCountLabel()
    }

    private func updateRatingUI() {
        starButtons.forEach { button in
            let isSelected = button.tag <= selectedRating.rawValue
            button.alpha = isSelected ? 1 : 0.28
        }
        ratingTitleLabel.text = selectedRating.title
    }

    private func updateCountLabel() {
        countLabel.text = "\(textView.text.count)/\(Layout.maxCharacters)"
    }

    private func animateIn() {
        guard cardView.alpha == 0 else {
            return
        }
        UIView.animate(withDuration: 0.24, delay: 0, options: [.curveEaseOut]) {
            self.dimmingView.alpha = 1
            self.cardView.alpha = 1
            self.cardView.transform = .identity
        }
    }

    private func dismissDialog(completion: (() -> Void)?) {
        UIView.animate(withDuration: 0.2, delay: 0, options: [.curveEaseIn]) {
            self.dimmingView.alpha = 0
            self.cardView.alpha = 0
            self.cardView.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
        } completion: { _ in
            self.dismiss(animated: false, completion: completion)
        }
    }
}
