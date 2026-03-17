//
//  TCICShareSheetViewController.swift
//  tcic_ios_simple_demo
//

import UIKit

private enum ShareOption: Int, CaseIterable {
    case wechat
    case moments
    case qq
    case weibo
    case link

    var title: String {
        switch self {
        case .wechat:
            return "微信"
        case .moments:
            return "朋友圈"
        case .qq:
            return "QQ"
        case .weibo:
            return "微博"
        case .link:
            return "链接"
        }
    }

    var symbol: String {
        switch self {
        case .wechat:
            return "微"
        case .moments:
            return "友"
        case .qq:
            return "Q"
        case .weibo:
            return "博"
        case .link:
            return "链"
        }
    }

    var backgroundColor: UIColor {
        switch self {
        case .wechat:
            return UIColor(red: 0.21, green: 0.82, blue: 0.38, alpha: 1)
        case .moments:
            return UIColor(red: 0.17, green: 0.80, blue: 0.34, alpha: 1)
        case .qq:
            return UIColor(red: 0.34, green: 0.57, blue: 0.96, alpha: 1)
        case .weibo:
            return UIColor(red: 0.97, green: 0.33, blue: 0.19, alpha: 1)
        case .link:
            return UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1)
        }
    }

    var textColor: UIColor {
        self == .link ? UIColor.darkGray : UIColor.white
    }
}

final class TCICShareSheetViewController: UIViewController {
    private enum Layout {
        static let sheetHeight: CGFloat = 226
        static let horizontalInset: CGFloat = 12
        static let bottomInset: CGFloat = 12
        static let cornerRadius: CGFloat = 28
        static let actionDiameter: CGFloat = 56
    }

    private let context: HeaderMorePanelContext
    private let dimmingView = UIControl()
    private let sheetView = UIView()
    private let actionsStackView = UIStackView()
    private var sheetBottomConstraint: NSLayoutConstraint?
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
        setupSheetView()
        setupContent()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateInIfNeeded()
    }

    private func setupDimmingView() {
        view.backgroundColor = .clear
        dimmingView.translatesAutoresizingMaskIntoConstraints = false
        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.22)
        dimmingView.alpha = 0
        dimmingView.addTarget(self, action: #selector(closeSheet), for: .touchUpInside)
        view.addSubview(dimmingView)

        NSLayoutConstraint.activate([
            dimmingView.topAnchor.constraint(equalTo: view.topAnchor),
            dimmingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimmingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimmingView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupSheetView() {
        sheetView.translatesAutoresizingMaskIntoConstraints = false
        sheetView.backgroundColor = .white
        sheetView.layer.cornerRadius = Layout.cornerRadius
        sheetView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        sheetView.clipsToBounds = true
        view.addSubview(sheetView)

        sheetBottomConstraint = sheetView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: Layout.sheetHeight)
        NSLayoutConstraint.activate([
            sheetView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Layout.horizontalInset),
            sheetView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Layout.horizontalInset),
            sheetView.heightAnchor.constraint(equalToConstant: Layout.sheetHeight),
            sheetBottomConstraint!
        ])
    }

    private func setupContent() {
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "分享到"
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textAlignment = .center
        titleLabel.textColor = UIColor(red: 0.19, green: 0.20, blue: 0.24, alpha: 1)

        actionsStackView.axis = .horizontal
        actionsStackView.alignment = .top
        actionsStackView.distribution = .fillEqually
        actionsStackView.spacing = 8
        actionsStackView.translatesAutoresizingMaskIntoConstraints = false
        ShareOption.allCases.forEach { actionsStackView.addArrangedSubview(makeActionView(for: $0)) }

        let cancelButton = UIButton(type: .system)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.setTitle("取消", for: .normal)
        cancelButton.setTitleColor(UIColor(red: 0.25, green: 0.26, blue: 0.30, alpha: 1), for: .normal)
        cancelButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .medium)
        cancelButton.addTarget(self, action: #selector(closeSheet), for: .touchUpInside)

        let divider = UIView()
        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.backgroundColor = UIColor(red: 0.93, green: 0.93, blue: 0.95, alpha: 1)

        sheetView.addSubview(titleLabel)
        sheetView.addSubview(actionsStackView)
        sheetView.addSubview(divider)
        sheetView.addSubview(cancelButton)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: sheetView.topAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: sheetView.centerXAnchor),
            actionsStackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            actionsStackView.leadingAnchor.constraint(equalTo: sheetView.leadingAnchor, constant: 20),
            actionsStackView.trailingAnchor.constraint(equalTo: sheetView.trailingAnchor, constant: -20),
            divider.leadingAnchor.constraint(equalTo: sheetView.leadingAnchor),
            divider.trailingAnchor.constraint(equalTo: sheetView.trailingAnchor),
            divider.bottomAnchor.constraint(equalTo: cancelButton.topAnchor),
            divider.heightAnchor.constraint(equalToConstant: 1),
            cancelButton.leadingAnchor.constraint(equalTo: sheetView.leadingAnchor),
            cancelButton.trailingAnchor.constraint(equalTo: sheetView.trailingAnchor),
            cancelButton.bottomAnchor.constraint(equalTo: sheetView.safeAreaLayoutGuide.bottomAnchor),
            cancelButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    private func makeActionView(for option: ShareOption) -> UIView {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.tag = option.rawValue
        button.backgroundColor = option.backgroundColor
        button.layer.cornerRadius = Layout.actionDiameter / 2
        button.setTitle(option.symbol, for: .normal)
        button.setTitleColor(option.textColor, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 22, weight: .bold)
        button.addTarget(self, action: #selector(handleShareOptionTap(_:)), for: .touchUpInside)

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = option.title
        titleLabel.textAlignment = .center
        titleLabel.font = .systemFont(ofSize: 13, weight: .medium)
        titleLabel.textColor = UIColor(red: 0.24, green: 0.25, blue: 0.29, alpha: 1)

        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(button)
        container.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            button.topAnchor.constraint(equalTo: container.topAnchor),
            button.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            button.widthAnchor.constraint(equalToConstant: Layout.actionDiameter),
            button.heightAnchor.constraint(equalToConstant: Layout.actionDiameter),
            titleLabel.topAnchor.constraint(equalTo: button.bottomAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        return container
    }

    private func animateInIfNeeded() {
        guard !hasAnimatedIn else {
            return
        }
        hasAnimatedIn = true
        view.layoutIfNeeded()
        sheetBottomConstraint?.constant = -Layout.bottomInset

        UIView.animate(withDuration: 0.24, delay: 0, options: [.curveEaseOut]) {
            self.dimmingView.alpha = 1
            self.view.layoutIfNeeded()
        }
    }

    @objc private func handleShareOptionTap(_ sender: UIButton) {
        guard let option = ShareOption(rawValue: sender.tag) else {
            return
        }
        let presenter = presentingViewController

        switch option {
        case .link:
            UIPasteboard.general.string = context.shareText
            dismissSheet {
                presenter?.presentAlert(
                    title: "链接已复制",
                    message: "课堂分享内容已复制到剪贴板。"
                )
            }
        case .wechat, .moments, .qq, .weibo:
            dismissSheet {
                guard let presenter else {
                    return
                }
                let activityVC = UIActivityViewController(
                    activityItems: [self.context.shareText],
                    applicationActivities: nil
                )
                if let popover = activityVC.popoverPresentationController {
                    popover.sourceView = presenter.view
                    popover.sourceRect = CGRect(
                        x: presenter.view.bounds.midX,
                        y: presenter.view.bounds.maxY - 40,
                        width: 1,
                        height: 1
                    )
                }
                presenter.present(activityVC, animated: true)
            }
        }
    }

    @objc private func closeSheet() {
        dismissSheet(completion: nil)
    }

    private func dismissSheet(completion: (() -> Void)?) {
        sheetBottomConstraint?.constant = Layout.sheetHeight

        UIView.animate(withDuration: 0.2, delay: 0, options: [.curveEaseIn]) {
            self.dimmingView.alpha = 0
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.dismiss(animated: false, completion: completion)
        }
    }
}
