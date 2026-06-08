import UIKit
import PixelTracker

/// Demo screen that mirrors the Android demo app:
/// a tall scrollable canvas with two full-screen images, a debug pixel
/// placed in the middle zone (off-screen by default), and a control panel
/// showing live tracking statistics.
final class ViewController: UIViewController {

    // MARK: - Configuration

    private let debugPixelSize: CGFloat = 40
    private var refreshTimeSeconds: TimeInterval = 5

    // MARK: - PixelTracker

    private var pixelHandle: PixelHandle?

    // MARK: - UI

    private let scrollView = UIScrollView()
    private let contentView = UIView()           // tall canvas inside scroll view

    // Control panel (pinned to bottom of screen)
    private let panelView = UIView()
    private let statusLabel = UILabel()
    private let appearancesLabel = UILabel()
    private let hintLabel = UILabel()
    private let refreshLabel = UILabel()
    private let decreaseButton = UIButton(type: .system)
    private let increaseButton = UIButton(type: .system)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "PixelTracker Demo"
        view.backgroundColor = .systemBackground
        buildScrollCanvas()
        buildControlPanel()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        setupPixelTracker()
        pixelHandle?.start()
        refreshUI()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        pixelHandle?.stop()
    }

    deinit {
        pixelHandle?.destroy()
    }

    // MARK: - Build UI

    private func buildScrollCanvas() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        // Scroll view fills the whole view (panel sits on top via z-order)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
        ])

        let screenH = UIScreen.main.bounds.height
        let tallHeight = screenH * 3  // 3× screen height just like Android

        contentView.heightAnchor.constraint(equalToConstant: tallHeight).isActive = true

        // ── Top image (first screen) ──
        let topImage = makeColorBlock(color: UIColor.systemBlue.withAlphaComponent(0.3), label: "Zone 1 – scroll down")
        topImage.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: screenH)
        contentView.addSubview(topImage)

        // ── Bottom image (third screen) ──
        let bottomImage = makeColorBlock(color: UIColor.systemOrange.withAlphaComponent(0.3), label: "Zone 3 – pixel is here!")
        bottomImage.frame = CGRect(x: 0, y: screenH * 2, width: UIScreen.main.bounds.width, height: screenH)
        contentView.addSubview(bottomImage)

        // Middle zone label
        let midLabel = UILabel()
        midLabel.text = "Zone 2 – keep scrolling…"
        midLabel.textAlignment = .center
        midLabel.textColor = .secondaryLabel
        midLabel.font = .systemFont(ofSize: 18, weight: .medium)
        midLabel.frame = CGRect(x: 0, y: screenH, width: UIScreen.main.bounds.width, height: screenH)
        contentView.addSubview(midLabel)
    }

    private func makeColorBlock(color: UIColor, label text: String) -> UIView {
        let view = UIView()
        view.backgroundColor = color

        let label = UILabel()
        label.text = text
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 20, weight: .semibold)
        label.textColor = .label
        label.numberOfLines = 0
        label.frame = CGRect(x: 20, y: 0, width: UIScreen.main.bounds.width - 40,
                             height: UIScreen.main.bounds.height)
        view.addSubview(label)
        return view
    }

    private func buildControlPanel() {
        panelView.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.95)
        panelView.layer.cornerRadius = 16
        panelView.layer.shadowColor = UIColor.black.cgColor
        panelView.layer.shadowOpacity = 0.12
        panelView.layer.shadowRadius = 8
        panelView.layer.shadowOffset = CGSize(width: 0, height: -2)
        panelView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panelView)

        NSLayoutConstraint.activate([
            panelView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            panelView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            panelView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        // Status
        statusLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        statusLabel.textAlignment = .center
        statusLabel.text = "Tracking…"
        statusLabel.textColor = .systemOrange

        // Appearances counter
        appearancesLabel.font = .systemFont(ofSize: 14)
        appearancesLabel.textAlignment = .center
        appearancesLabel.textColor = .secondaryLabel
        appearancesLabel.text = "Total appearances: 0"

        // Hint
        hintLabel.font = .systemFont(ofSize: 13)
        hintLabel.textAlignment = .center
        hintLabel.textColor = .secondaryLabel
        hintLabel.numberOfLines = 2
        hintLabel.text = "Scroll to the third zone to reveal the pixel"

        // Refresh row
        refreshLabel.font = .systemFont(ofSize: 15)
        refreshLabel.textColor = .label
        refreshLabel.text = "Refresh: \(Int(refreshTimeSeconds))s"

        decreaseButton.setTitle("−", for: .normal)
        decreaseButton.titleLabel?.font = .systemFont(ofSize: 22, weight: .bold)
        decreaseButton.backgroundColor = UIColor.systemGreen
        decreaseButton.setTitleColor(.white, for: .normal)
        decreaseButton.layer.cornerRadius = 8
        decreaseButton.addTarget(self, action: #selector(didTapDecrease), for: .touchUpInside)

        increaseButton.setTitle("+", for: .normal)
        increaseButton.titleLabel?.font = .systemFont(ofSize: 22, weight: .bold)
        increaseButton.backgroundColor = UIColor.systemGreen
        increaseButton.setTitleColor(.white, for: .normal)
        increaseButton.layer.cornerRadius = 8
        increaseButton.addTarget(self, action: #selector(didTapIncrease), for: .touchUpInside)

        // Refresh row stack
        let refreshStack = UIStackView(arrangedSubviews: [decreaseButton, refreshLabel, increaseButton])
        refreshStack.axis = .horizontal
        refreshStack.spacing = 12
        refreshStack.alignment = .center
        refreshStack.distribution = .equalCentering

        decreaseButton.widthAnchor.constraint(equalToConstant: 44).isActive = true
        decreaseButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        increaseButton.widthAnchor.constraint(equalToConstant: 44).isActive = true
        increaseButton.heightAnchor.constraint(equalToConstant: 44).isActive = true

        // Outer stack
        let stack = UIStackView(arrangedSubviews: [statusLabel, appearancesLabel, refreshStack, hintLabel])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        panelView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: panelView.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -24),
            stack.bottomAnchor.constraint(equalTo: panelView.safeAreaLayoutGuide.bottomAnchor, constant: -12),
        ])
    }

    // MARK: - PixelTracker setup

    private func setupPixelTracker() {
        guard pixelHandle == nil else { return }
        guard PixelTracker.isInitialized else {
            hintLabel.text = "⚠️ SDK not initialized"
            return
        }

        // Container positioned at 1.5× screen height (off-screen on launch)
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(container)

        let screenH = UIScreen.main.bounds.height
        let screenW = UIScreen.main.bounds.width

        NSLayoutConstraint.activate([
            container.widthAnchor.constraint(equalToConstant: debugPixelSize),
            container.heightAnchor.constraint(equalToConstant: debugPixelSize),
            container.topAnchor.constraint(equalTo: contentView.topAnchor, constant: screenH * 2.4),
            container.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
        ])

        let config = PixelConfig(
            pixelId: "demo_pixel_\(Int(Date().timeIntervalSince1970))",
            refreshTimeSeconds: refreshTimeSeconds,
            pixelSize: debugPixelSize,
            visibilityThreshold: 30,
            color: .systemRed
        )

        pixelHandle = PixelTracker.attach(to: container, config: config)
        pixelHandle?.setDelegate(self)
        pixelHandle?.setVisibilityCheckInterval(3)
    }

    // MARK: - Refresh controls

    @objc private func didTapDecrease() {
        guard refreshTimeSeconds > 0 else { return }
        refreshTimeSeconds -= 1
        applyRefreshChange()
    }

    @objc private func didTapIncrease() {
        refreshTimeSeconds += 1
        applyRefreshChange()
    }

    private func applyRefreshChange() {
        pixelHandle?.updateRefreshTime(refreshTimeSeconds)
        refreshUI()
    }

    // MARK: - UI updates

    private func refreshUI() {
        let displayTime = refreshTimeSeconds == 0 ? "Off" : "\(Int(refreshTimeSeconds))s"
        refreshLabel.text = "Refresh: \(displayTime)"
        decreaseButton.isEnabled = refreshTimeSeconds > 0
        decreaseButton.backgroundColor = refreshTimeSeconds > 0 ? .systemGreen : .systemGray

        guard let handle = pixelHandle else { return }
        let s = handle.stats
        appearancesLabel.text = "Total appearances: \(s.totalAppearances)"

        if s.isCurrentlyVisible && s.refreshEnabled && s.nextRefreshInMs > 0 {
            let secs = Int(s.nextRefreshInMs / 1_000) + 1
            hintLabel.text = "Next view counted in ~\(secs)s"
        } else if s.refreshEnabled {
            hintLabel.text = "Refresh every \(Int(refreshTimeSeconds))s while visible"
        } else {
            hintLabel.text = "Refresh off – scroll away and back to count again"
        }
    }

    private func updateStatus(text: String, color: UIColor) {
        DispatchQueue.main.async { [weak self] in
            self?.statusLabel.text = text
            self?.statusLabel.textColor = color
            self?.refreshUI()
        }
    }

    private func showToast(_ message: String) {
        let label = UILabel()
        label.text = message
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .white
        label.backgroundColor = UIColor.black.withAlphaComponent(0.75)
        label.textAlignment = .center
        label.layer.cornerRadius = 10
        label.clipsToBounds = true
        label.numberOfLines = 0
        label.alpha = 0

        let padding: CGFloat = 24
        let size = label.sizeThatFits(CGSize(width: view.bounds.width - padding * 2, height: .greatestFiniteMagnitude))
        label.frame = CGRect(
            x: padding,
            y: view.bounds.height - panelView.bounds.height - size.height - 24 - 16,
            width: view.bounds.width - padding * 2,
            height: size.height + 20
        )
        view.addSubview(label)

        UIView.animate(withDuration: 0.3, animations: { label.alpha = 1 }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.8, animations: { label.alpha = 0 }) { _ in
                label.removeFromSuperview()
            }
        }
    }
}

// MARK: - PixelEventDelegate

extension ViewController: PixelEventDelegate {

    func pixelDidAppear(pixelId: String, timestamp: String) {
        let msg = refreshTimeSeconds > 0
            ? "👁 Pixel visible – refreshes every \(Int(refreshTimeSeconds))s"
            : "👁 Pixel visible"
        showToast(msg)
        updateStatus(text: "Visible", color: .systemGreen)
    }

    func pixelDidDisappear(pixelId: String, timestamp: String) {
        showToast("👻 Pixel hidden")
        updateStatus(text: "Hidden", color: .systemRed)
    }

    func pixelDidRefresh(pixelId: String, timestamp: String) {
        showToast("🔄 New view counted (refresh)")
        updateStatus(text: "New view", color: .systemOrange)
    }

    func pixelDidEncounterError(pixelId: String, error: String, timestamp: String) {
        print("PixelTracker error [\(pixelId)]: \(error)")
    }
}
