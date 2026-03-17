//
//  TCICEvaluationButtonViewCreator.swift
//  tcic_ios_simple_demo
//

import Flutter
import UIKit
import tcic_ios

final class TCICEvaluationButtonViewCreator: TCICViewFactory {
    private let onTap: () -> Void

    init(messenger: FlutterBinaryMessenger, onTap: @escaping () -> Void) {
        self.onTap = onTap
        super.init(messenger: messenger)
    }

    override func createNativeView(frame: CGRect, viewId: Int64, args: Any?) -> UIView {
        TCICEvaluationFloatingButtonView(frame: frame, onTap: onTap)
    }
}

private final class TCICEvaluationFloatingButtonView: UIControl {
    private enum Layout {
        static let buttonSize: CGFloat = 72
        static let panelCornerRadius: CGFloat = 22
        static let outerCircleSize: CGFloat = 46
        static let innerCircleSize: CGFloat = 36
    }

    private let onTap: () -> Void
    private let panelView = UIView()
    private let glowCircleView = UIView()
    private let coreCircleView = UIView()
    private let titleLabel = UILabel()

    init(frame: CGRect, onTap: @escaping () -> Void) {
        self.onTap = onTap
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: Layout.buttonSize, height: Layout.buttonSize)
    }

    override var isHighlighted: Bool {
        didSet {
            let scale: CGFloat = isHighlighted ? 0.94 : 1
            UIView.animate(withDuration: 0.16) {
                self.transform = CGAffineTransform(scaleX: scale, y: scale)
            }
        }
    }

    private func setupView() {
        backgroundColor = .clear
        clipsToBounds = false
        addTarget(self, action: #selector(handleTap), for: .touchUpInside)

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.34
        layer.shadowRadius = 14
        layer.shadowOffset = CGSize(width: 0, height: 8)

        panelView.translatesAutoresizingMaskIntoConstraints = false
        panelView.backgroundColor = UIColor(red: 0.11, green: 0.11, blue: 0.14, alpha: 0.94)
        panelView.layer.cornerRadius = Layout.panelCornerRadius
        panelView.isUserInteractionEnabled = false
        addSubview(panelView)

        glowCircleView.translatesAutoresizingMaskIntoConstraints = false
        glowCircleView.backgroundColor = UIColor(red: 0.98, green: 0.87, blue: 0.36, alpha: 0.28)
        glowCircleView.layer.cornerRadius = Layout.outerCircleSize / 2
        glowCircleView.layer.borderWidth = 1.5
        glowCircleView.layer.borderColor = UIColor(red: 1.0, green: 0.88, blue: 0.32, alpha: 0.55).cgColor
        glowCircleView.isUserInteractionEnabled = false
        panelView.addSubview(glowCircleView)

        coreCircleView.translatesAutoresizingMaskIntoConstraints = false
        coreCircleView.backgroundColor = UIColor(red: 0.92, green: 0.78, blue: 0.17, alpha: 1)
        coreCircleView.layer.cornerRadius = Layout.innerCircleSize / 2
        coreCircleView.layer.borderWidth = 1
        coreCircleView.layer.borderColor = UIColor(red: 1.0, green: 0.93, blue: 0.60, alpha: 0.7).cgColor
        coreCircleView.isUserInteractionEnabled = false
        panelView.addSubview(coreCircleView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "评"
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 21, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.isUserInteractionEnabled = false
        coreCircleView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            panelView.widthAnchor.constraint(equalToConstant: Layout.buttonSize),
            panelView.heightAnchor.constraint(equalToConstant: Layout.buttonSize),
            panelView.centerXAnchor.constraint(equalTo: centerXAnchor),
            panelView.centerYAnchor.constraint(equalTo: centerYAnchor),

            glowCircleView.widthAnchor.constraint(equalToConstant: Layout.outerCircleSize),
            glowCircleView.heightAnchor.constraint(equalToConstant: Layout.outerCircleSize),
            glowCircleView.centerXAnchor.constraint(equalTo: panelView.centerXAnchor),
            glowCircleView.centerYAnchor.constraint(equalTo: panelView.centerYAnchor),

            coreCircleView.widthAnchor.constraint(equalToConstant: Layout.innerCircleSize),
            coreCircleView.heightAnchor.constraint(equalToConstant: Layout.innerCircleSize),
            coreCircleView.centerXAnchor.constraint(equalTo: glowCircleView.centerXAnchor),
            coreCircleView.centerYAnchor.constraint(equalTo: glowCircleView.centerYAnchor),

            titleLabel.centerXAnchor.constraint(equalTo: coreCircleView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: coreCircleView.centerYAnchor)
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.shadowPath = UIBezierPath(
            roundedRect: bounds,
            cornerRadius: Layout.panelCornerRadius
        ).cgPath
    }

    @objc private func handleTap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onTap()
    }
}
