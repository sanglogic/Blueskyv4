import UIKit
import Darwin

final class BlueskyV4MenuViewController: UIViewController {

    private let panelView = UIView()
    private let segmentedControl = UISegmentedControl(items: ["Key", "Main"])
    private let keyContainer = UIView()
    private let mainContainer = UIView()

    private let keyInputField = UITextField()
    private let confirmKeyButton = UIButton(type: .system)
    private let keyStatusLabel = UILabel()

    private let countdownLabel = UILabel()
    private let setpowLabel = UILabel()
    private let setpowSwitch = UISwitch()

    private var remainingSeconds: TimeInterval = 0
    private var countdownTimer: Timer?
    private var dylibHandle: UnsafeMutableRawPointer?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        setupNeonPanel()
        setupKeyTab()
        setupMainTab()
        switchTab(index: 0)
    }

    deinit {
        countdownTimer?.invalidate()
        if let handle = dylibHandle {
            dlclose(handle)
        }
    }

    private func setupNeonPanel() {
        let neonCyan = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)
        let neonPink = UIColor(red: 1.0, green: 0.15, blue: 0.65, alpha: 1.0)
        let bgDark = UIColor(red: 0.06, green: 0.07, blue: 0.12, alpha: 0.96)

        panelView.translatesAutoresizingMaskIntoConstraints = false
        panelView.backgroundColor = bgDark
        panelView.layer.cornerRadius = 22
        panelView.layer.borderWidth = 2
        panelView.layer.borderColor = neonCyan.cgColor
        panelView.layer.shadowColor = neonCyan.cgColor
        panelView.layer.shadowRadius = 14
        panelView.layer.shadowOpacity = 0.75
        panelView.layer.shadowOffset = .zero
        view.addSubview(panelView)

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "BLUESKYV4"
        titleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .black)
        titleLabel.textColor = neonCyan

        let adLabel = UILabel()
        adLabel.translatesAutoresizingMaskIntoConstraints = false
        adLabel.text = "ad:@ngottansang011"
        adLabel.font = .monospacedSystemFont(ofSize: 12, weight: .semibold)
        adLabel.textColor = neonPink

        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.backgroundColor = UIColor(white: 0.14, alpha: 1.0)
        segmentedControl.selectedSegmentTintColor = neonCyan
        segmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.black, .font: UIFont.boldSystemFont(ofSize: 14)], for: .selected)
        segmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 14)], for: .normal)
        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)

        keyContainer.translatesAutoresizingMaskIntoConstraints = false
        mainContainer.translatesAutoresizingMaskIntoConstraints = false

        panelView.addSubview(titleLabel)
        panelView.addSubview(adLabel)
        panelView.addSubview(segmentedControl)
        panelView.addSubview(keyContainer)
        panelView.addSubview(mainContainer)

        NSLayoutConstraint.activate([
            panelView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            panelView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            panelView.widthAnchor.constraint(equalToConstant: 330),
            panelView.heightAnchor.constraint(equalToConstant: 300),

            titleLabel.topAnchor.constraint(equalTo: panelView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 18),

            adLabel.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            adLabel.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -18),

            segmentedControl.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 14),
            segmentedControl.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 18),
            segmentedControl.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -18),
            segmentedControl.heightAnchor.constraint(equalToConstant: 34),

            keyContainer.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            keyContainer.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 18),
            keyContainer.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -18),
            keyContainer.bottomAnchor.constraint(equalTo: panelView.bottomAnchor, constant: -18),

            mainContainer.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            mainContainer.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 18),
            mainContainer.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -18),
            mainContainer.bottomAnchor.constraint(equalTo: panelView.bottomAnchor, constant: -18)
        ])
    }

    private func setupKeyTab() {
        let neonCyan = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)

        keyInputField.translatesAutoresizingMaskIntoConstraints = false
        keyInputField.placeholder = "Nhap key..."
        keyInputField.textColor = .white
        keyInputField.backgroundColor = UIColor(white: 0.14, alpha: 1.0)
        keyInputField.layer.cornerRadius = 12
        keyInputField.layer.borderWidth = 1
        keyInputField.layer.borderColor = neonCyan.withAlphaComponent(0.6).cgColor
        keyInputField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        keyInputField.leftViewMode = .always

        confirmKeyButton.translatesAutoresizingMaskIntoConstraints = false
        confirmKeyButton.setTitle("xác nhận", for: .normal)
        confirmKeyButton.setTitleColor(.black, for: .normal)
        confirmKeyButton.titleLabel?.font = .boldSystemFont(ofSize: 15)
        confirmKeyButton.backgroundColor = neonCyan
        confirmKeyButton.layer.cornerRadius = 12
        confirmKeyButton.addTarget(self, action: #selector(verifyKeyTapped), for: .touchUpInside)

        keyStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        keyStatusLabel.text = "Trang thai: Chua xac nhan key"
        keyStatusLabel.textColor = UIColor(white: 0.78, alpha: 1.0)
        keyStatusLabel.font = .systemFont(ofSize: 13)
        keyStatusLabel.numberOfLines = 2

        keyContainer.addSubview(keyInputField)
        keyContainer.addSubview(confirmKeyButton)
        keyContainer.addSubview(keyStatusLabel)

        NSLayoutConstraint.activate([
            keyInputField.topAnchor.constraint(equalTo: keyContainer.topAnchor),
            keyInputField.leadingAnchor.constraint(equalTo: keyContainer.leadingAnchor),
            keyInputField.trailingAnchor.constraint(equalTo: keyContainer.trailingAnchor),
            keyInputField.heightAnchor.constraint(equalToConstant: 42),

            confirmKeyButton.topAnchor.constraint(equalTo: keyInputField.bottomAnchor, constant: 12),
            confirmKeyButton.leadingAnchor.constraint(equalTo: keyContainer.leadingAnchor),
            confirmKeyButton.trailingAnchor.constraint(equalTo: keyContainer.trailingAnchor),
            confirmKeyButton.heightAnchor.constraint(equalToConstant: 42),

            keyStatusLabel.topAnchor.constraint(equalTo: confirmKeyButton.bottomAnchor, constant: 14),
            keyStatusLabel.leadingAnchor.constraint(equalTo: keyContainer.leadingAnchor),
            keyStatusLabel.trailingAnchor.constraint(equalTo: keyContainer.trailingAnchor)
        ])
    }

    private func setupMainTab() {
        let neonCyan = UIColor(red: 0.0, green: 0.95, blue: 1.0, alpha: 1.0)

        countdownLabel.translatesAutoresizingMaskIntoConstraints = false
        countdownLabel.text = "Thoi gian key con: 00:00:00"
        countdownLabel.textColor = neonCyan
        countdownLabel.font = .monospacedSystemFont(ofSize: 14, weight: .bold)

        setpowLabel.translatesAutoresizingMaskIntoConstraints = false
        setpowLabel.text = "setpow (duyphapios.dylib)"
        setpowLabel.textColor = .white
        setpowLabel.font = .systemFont(ofSize: 15, weight: .semibold)

        setpowSwitch.translatesAutoresizingMaskIntoConstraints = false
        setpowSwitch.onTintColor = neonCyan
        setpowSwitch.addTarget(self, action: #selector(setpowToggled(_:)), for: .valueChanged)

        mainContainer.addSubview(countdownLabel)
        mainContainer.addSubview(setpowLabel)
        mainContainer.addSubview(setpowSwitch)

        NSLayoutConstraint.activate([
            countdownLabel.topAnchor.constraint(equalTo: mainContainer.topAnchor, constant: 8),
            countdownLabel.leadingAnchor.constraint(equalTo: mainContainer.leadingAnchor),
            countdownLabel.trailingAnchor.constraint(equalTo: mainContainer.trailingAnchor),

            setpowLabel.topAnchor.constraint(equalTo: countdownLabel.bottomAnchor, constant: 24),
            setpowLabel.leadingAnchor.constraint(equalTo: mainContainer.leadingAnchor),
            setpowLabel.centerYAnchor.constraint(equalTo: setpowSwitch.centerYAnchor),

            setpowSwitch.trailingAnchor.constraint(equalTo: mainContainer.trailingAnchor)
        ])
    }

    @objc private func segmentChanged() {
        switchTab(index: segmentedControl.selectedSegmentIndex)
    }

    private func switchTab(index: Int) {
        keyContainer.isHidden = (index != 0)
        mainContainer.isHidden = (index != 1)
    }

    @objc private func verifyKeyTapped() {
        let enteredKey = (keyInputField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !enteredKey.isEmpty else {
            keyStatusLabel.text = "Vui long nhap key truoc khi xac nhan."
            return
        }
        remainingSeconds = 86400
        startCountdown()
        keyStatusLabel.text = "Key hop le! Chuyen sang tab Main."
        segmentedControl.selectedSegmentIndex = 1
        switchTab(index: 1)
    }

    private func startCountdown() {
        countdownTimer?.invalidate()
        updateCountdownText()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.remainingSeconds > 0 {
                self.remainingSeconds -= 1
                self.updateCountdownText()
            } else {
                self.countdownTimer?.invalidate()
                self.countdownLabel.text = "Thoi gian key con: Het han"
            }
        }
    }

    private func updateCountdownText() {
        let total = Int(remainingSeconds)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        countdownLabel.text = String(format: "Thoi gian key con: %02d:%02d:%02d", hours, minutes, seconds)
    }

    @objc private func setpowToggled(_ sender: UISwitch) {
        if sender.isOn {
            let success = loadDylibFromFrameworks(named: "duyphapios.dylib")
            setpowLabel.text = success ? "setpow: DANG CHAY duyphapios.dylib" : "setpow: LOI NAP DYLIB"
        } else {
            if let handle = dylibHandle {
                dlclose(handle)
                dylibHandle = nil
            }
            setpowLabel.text = "setpow (duyphapios.dylib)"
        }
    }

    private func loadDylibFromFrameworks(named fileName: String) -> Bool {
        if dylibHandle != nil { return true }
        let frameworksPath = Bundle.main.bundlePath + "/Frameworks/" + fileName
        guard FileManager.default.fileExists(atPath: frameworksPath) else {
            return false
        }
        dylibHandle = dlopen(frameworksPath, RTLD_NOW)
        return dylibHandle != nil
    }
}
