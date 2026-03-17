//
//  TCICMorePanelViewController.swift
//  tcic_ios_simple_demo
//

import UIKit

private enum MorePanelAction: Int, CaseIterable {
    case share
    case favorite
    case feedback

    var title: String {
        switch self {
        case .share:
            return "分享"
        case .favorite:
            return "收藏"
        case .feedback:
            return "反馈"
        }
    }

    var iconName: String {
        switch self {
        case .share:
            return "square.and.arrow.up"
        case .favorite:
            return "star"
        case .feedback:
            return "bubble.left.and.pencil"
        }
    }
}

final class TCICMorePanelViewController: UIViewController {
    private enum Layout {
        static let panelWidth: CGFloat = 316
        static let animationDuration: TimeInterval = 0.24
        static let panelInset: CGFloat = 12
        static let cornerRadius: CGFloat = 24
    }

    private let context: HeaderMorePanelContext
    private let dimmingView = UIControl()
    private let panelView = UIView()
    private let headerView = UIView()
    private let rowsStackView = UIStackView()
    private var panelTrailingConstraint: NSLayoutConstraint?
    private var hasAnimatedIn = false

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
        setupPanelView()
        setupHeaderView()
        setupRows()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animatePanelIfNeeded()
    }

    private func setupDimmingView() {
        view.backgroundColor = .clear
        dimmingView.translatesAutoresizingMaskIntoConstraints = false
        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.18)
        dimmingView.alpha = 0
        dimmingView.addTarget(self, action: #selector(closePanel), for: .touchUpInside)
        view.addSubview(dimmingView)

        NSLayoutConstraint.activate([
            dimmingView.topAnchor.constraint(equalTo: view.topAnchor),
            dimmingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimmingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimmingView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupPanelView() {
        panelView.translatesAutoresizingMaskIntoConstraints = false
        panelView.backgroundColor = UIColor(red: 0.12, green: 0.13, blue: 0.18, alpha: 1)
        panelView.layer.cornerRadius = Layout.cornerRadius
        panelView.clipsToBounds = true
        view.addSubview(panelView)

        panelTrailingConstraint = panelView.trailingAnchor.constraint(
            equalTo: view.trailingAnchor,
            constant: Layout.panelWidth + Layout.panelInset
        )

        NSLayoutConstraint.activate([
            panelView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Layout.panelInset),
            panelView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Layout.panelInset),
            panelView.widthAnchor.constraint(equalToConstant: Layout.panelWidth),
            panelTrailingConstraint!
        ])
    }

    private func setupHeaderView() {
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "更多"
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 22, weight: .semibold)

        let closeButton = UIButton(type: .system)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.tintColor = .white
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.addTarget(self, action: #selector(closePanel), for: .touchUpInside)

        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(titleLabel)
        headerView.addSubview(closeButton)
        panelView.addSubview(headerView)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: panelView.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 20),
            headerView.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -16),
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: closeButton.centerYAnchor),
            closeButton.topAnchor.constraint(equalTo: headerView.topAnchor),
            closeButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            closeButton.widthAnchor.constraint(equalToConstant: 32),
            closeButton.heightAnchor.constraint(equalToConstant: 32),
            closeButton.bottomAnchor.constraint(equalTo: headerView.bottomAnchor)
        ])
    }

    private func setupRows() {
        rowsStackView.axis = .vertical
        rowsStackView.translatesAutoresizingMaskIntoConstraints = false
        MorePanelAction.allCases.forEach { action in
            rowsStackView.addArrangedSubview(makeActionRow(for: action))
        }
        panelView.addSubview(rowsStackView)

        NSLayoutConstraint.activate([
            rowsStackView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 18),
            rowsStackView.leadingAnchor.constraint(equalTo: panelView.leadingAnchor),
            rowsStackView.trailingAnchor.constraint(equalTo: panelView.trailingAnchor)
        ])
    }

    private func makeActionRow(for action: MorePanelAction) -> UIView {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.tag = action.rawValue
        button.tintColor = .white
        button.contentHorizontalAlignment = .leading
        button.titleLabel?.font = .systemFont(ofSize: 22, weight: .medium)
        button.contentEdgeInsets = UIEdgeInsets(top: 28, left: 28, bottom: 28, right: 28)
        button.setImage(UIImage(systemName: action.iconName), for: .normal)
        button.setTitle("  \(action.title)", for: .normal)
        button.addTarget(self, action: #selector(handleActionTap(_:)), for: .touchUpInside)

        let separator = UIView()
        separator.translatesAutoresizingMaskIntoConstraints = false
        separator.backgroundColor = UIColor.white.withAlphaComponent(0.06)

        let rowView = UIView()
        rowView.translatesAutoresizingMaskIntoConstraints = false
        rowView.addSubview(button)
        rowView.addSubview(separator)

        NSLayoutConstraint.activate([
            button.topAnchor.constraint(equalTo: rowView.topAnchor),
            button.leadingAnchor.constraint(equalTo: rowView.leadingAnchor),
            button.trailingAnchor.constraint(equalTo: rowView.trailingAnchor),
            button.bottomAnchor.constraint(equalTo: rowView.bottomAnchor),
            separator.leadingAnchor.constraint(equalTo: rowView.leadingAnchor, constant: 20),
            separator.trailingAnchor.constraint(equalTo: rowView.trailingAnchor, constant: -20),
            separator.bottomAnchor.constraint(equalTo: rowView.bottomAnchor),
            separator.heightAnchor.constraint(equalToConstant: 1)
        ])
        return rowView
    }

    private func animatePanelIfNeeded() {
        guard !hasAnimatedIn else {
            return
        }
        hasAnimatedIn = true
        view.layoutIfNeeded()
        panelTrailingConstraint?.constant = -Layout.panelInset

        UIView.animate(
            withDuration: Layout.animationDuration,
            delay: 0,
            options: [.curveEaseOut]
        ) {
            self.dimmingView.alpha = 1
            self.view.layoutIfNeeded()
        }
    }

    @objc private func handleActionTap(_ sender: UIButton) {
        guard let action = MorePanelAction(rawValue: sender.tag) else {
            return
        }
        handleAction(action)
    }

    @objc private func closePanel() {
        dismissPanel(completion: nil)
    }

    private func handleAction(_ action: MorePanelAction) {
        let presenter = presentingViewController

        switch action {
        case .share:
            dismissPanel {
                guard let presenter else { return }
                let shareSheet = TCICShareSheetViewController(context: self.context)
                shareSheet.modalPresentationStyle = .overFullScreen
                presenter.present(shareSheet, animated: false)
            }
        case .favorite:
            dismissPanel {
                presenter?.presentAlert(title: "收藏", message: "已触发收藏动作。")
            }
        case .feedback:
            dismissPanel {
                guard let presenter else { return }
                let feedbackDialog = TCICFeedbackDialogViewController(context: self.context)
                feedbackDialog.modalPresentationStyle = .overFullScreen
                presenter.present(feedbackDialog, animated: false)
            }
        }
    }

    private func dismissPanel(completion: (() -> Void)?) {
        panelTrailingConstraint?.constant = Layout.panelWidth + Layout.panelInset

        UIView.animate(
            withDuration: 0.22,
            delay: 0,
            options: [.curveEaseIn]
        ) {
            self.dimmingView.alpha = 0
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.dismiss(animated: false, completion: completion)
        }
    }
}
