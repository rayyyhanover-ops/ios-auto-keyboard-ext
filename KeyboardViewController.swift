import UIKit
import Foundation

// MARK: - Main Keyboard Class
class KeyboardViewController: UIInputViewController {

    // UI Elements
    private var menuButton: UIButton!
    private var dropdownMenu: UIView!
    private var modeLabel: UILabel!
    private var limitLabel: UILabel!
    private var leftArrow: UIButton!
    private var rightArrow: UIButton!
    
    // State Variables
    var currentMode: Mode = .off
    var charLimit: Int = 5
    
    enum Mode {
        case off
        case alpha
        case num
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Initialize UI
        setupUI()
        
        // Set Initial State
        updateStatusLabel()
    }

    // MARK: - UI Setup (Programmatic for simplicity)
    private func setupUI() {
        view.backgroundColor = UIColor.systemBackground
        
        // 1. Top Bar Container
        let topBar = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 50))
        topBar.backgroundColor = UIColor.secondarySystemBackground
        view.addSubview(topBar)
        
        // 2. 3-Dot Menu Button (Top Right)
        menuButton = UIButton(type: .custom)
        menuButton.setTitle("⋮", for: .normal)
        menuButton.titleLabel?.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        menuButton.frame = CGRect(x: view.frame.width - 50, y: 10, width: 40, height: 30)
        menuButton.addTarget(self, action: #selector(toggleMenu), for: .touchUpInside)
        topBar.addSubview(menuButton)
        
        // 3. Dropdown Menu Container
        dropdownMenu = UIView(frame: CGRect(x: view.frame.width - 220, y: 50, width: 210, height: 260))
        dropdownMenu.backgroundColor = UIColor.white
        dropdownMenu.layer.cornerRadius = 12
        dropdownMenu.layer.shadowColor = UIColor.black.cgColor
        dropdownMenu.layer.shadowOffset = CGSize(width: 0, height: 4)
        dropdownMenu.layer.shadowOpacity = 0.3
        dropdownMenu.isHidden = true
        
        // Menu Items
        let alphaBtn = createMenuItem(title: "Auto Alpha", action: #selector(setAlphaMode))
        let numBtn = createMenuItem(title: "Auto Number", action: #selector(setNumMode))
        
        // Limit Controls Section
        limitLabel = UILabel(frame: CGRect(x: 10, y: 130, width: 190, height: 25))
        limitLabel.text = "Limit: 5"
        limitLabel.textAlignment = .center
        limitLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        
        leftArrow = createSmallButton(title: "<", action: #selector(decreaseLimit))
        rightArrow = createSmallButton(title: ">", action: #selector(increaseLimit))
        
        let arrowContainer = UIView(frame: CGRect(x: 20, y: 165, width: 170, height: 40))
        leftArrow.frame = CGRect(x: 10, y: 0, width: 40, height: 40)
        rightArrow.frame = CGRect(x: 120, y: 0, width: 40, height: 40)
        
        arrowContainer.addSubview(leftArrow)
        arrowContainer.addSubview(rightArrow)
        
        dropdownMenu.addSubview(alphaBtn)
        dropdownMenu.addSubview(numBtn)
        dropdownMenu.addSubview(limitLabel)
        dropdownMenu.addSubview(arrowContainer)
        
        view.addSubview(dropdownMenu)
        
        // 4. Keyboard Keys Grid
        setupKeys()
    }
    
    private func createMenuItem(title: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .custom)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        btn.frame = CGRect(x: 0, y: 0, width: 210, height: 50)
        btn.addTarget(self, action: action, for: .touchUpInside)
        
        // Separator Line
        let separator = UIView(frame: CGRect(x: 0, y: 49, width: 210, height: 1))
        separator.backgroundColor = UIColor.lightGray
        btn.addSubview(separator)
        return btn
    }
    
    private func createSmallButton(title: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 20)
        btn.backgroundColor = UIColor.systemGray5
        btn.layer.cornerRadius = 8
        return btn
    }

    private func setupKeys() {
        let keysView = UIView(frame: CGRect(x: 0, y: 50, width: view.frame.width, height: view.frame.height - 50))
        view.addSubview(keysView)
        
        // Define Keys Layout
        let rows: [[String]] = [
            ["Q","W","E","R","T","Y","U","I","O","P"],
            ["A","S","D","F","G","H","J","K","L"],
            ["Z","X","C","V","B","N","M"]
        ]
        
        var keyIndex = 0
        for (rowIndex, rowKeys) in rows.enumerated() {
            let yOffset: CGFloat = CGFloat(rowIndex * 55) + 10
            let xOffset: CGFloat = (rowIndex == 1) ? 20 : ((rowIndex == 2) ? 40 : 0)
            
            for col in 0..<rowKeys.count {
                let keyChar = rowKeys[col]
                let isAlpha = keyChar.first?.isLetter ?? false
                
                let btn = UIButton(type: .system)
                btn.setTitle(keyChar, for: .normal)
                btn.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
                btn.backgroundColor = UIColor.white
                btn.layer.borderWidth = 1
                btn.layer.borderColor = UIColor.lightGray.cgColor
                btn.layer.cornerRadius = 8
                
                // Dynamic Width for last key in row
                let width = (col == rowKeys.count - 1 && rowIndex == 0) ? 50 : 35
                
                btn.frame = CGRect(x: CGFloat(col * 35) + xOffset, y: yOffset, width: width, height: 45)
                
                // Store type in tag: 1 for Alpha, 0 for Number/Symbol
                btn.tag = isAlpha ? 1 : 0
                
                btn.addTarget(self, action: #selector(keyTapped(_:)), for: .touchUpInside)
                keysView.addSubview(btn)
                
                keyIndex += 1
            }
        }
        
        // Space Bar
        let spaceBtn = UIButton(type: .system)
        spaceBtn.setTitle("Space", for: .normal)
        spaceBtn.frame = CGRect(x: 0, y: 200, width: view.frame.width - 20, height: 45)
        spaceBtn.backgroundColor = UIColor.systemGray5
        keysView.addSubview(spaceBtn)
    }

    // MARK: - Actions
    
    @objc func toggleMenu() {
        dropdownMenu.isHidden = !dropdownMenu.isHidden
    }

    @objc func setAlphaMode() {
        currentMode = .alpha
        updateStatusLabel()
        dropdownMenu.isHidden = true
    }

    @objc func setNumMode() {
        currentMode = .num
        updateStatusLabel()
        dropdownMenu.isHidden = true
    }

    @objc func decreaseLimit() {
        if charLimit > 1 {
            charLimit -= 1
            updateStatusLabel()
        }
    }

    @objc func increaseLimit() {
        if charLimit < 20 {
            charLimit += 1
            updateStatusLabel()
        }
    }

    private func updateStatusLabel() {
        let modeStr = currentMode == .off ? "OFF" : (currentMode == .alpha ? "ALPHA" : "NUM")
        limitLabel.text = "Mode: \(modeStr) | Limit: \(charLimit)"
        
        // Visual feedback for selected mode
        if currentMode == .alpha {
            limitLabel.textColor = UIColor.systemBlue
        } else if currentMode == .num {
            limitLabel.textColor = UIColor.systemGreen
        } else {
            limitLabel.textColor = UIColor.black
        }
    }

    @objc func keyTapped(_ sender: UIButton) {
        let character = (sender.title(for: .normal) ?? "")
        
        // Auto Send Logic
        if currentMode != .off {
            let isAlpha = sender.tag == 1
            
            var shouldAutoSend = false
            
            if currentMode == .alpha && isAlpha {
                shouldAutoSend = true
            } else if currentMode == .num && !isAlpha {
                shouldAutoSend = true
            }
            
            if shouldAutoSend {
                // 1. Insert Text
                insertText(character)
                
                // 2. Haptic Feedback
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
                
                // 3. Visual Flash
                sender.backgroundColor = UIColor.systemGreen
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    sender.backgroundColor = UIColor.white
                }
                return
            }
        }
        
        // Standard Behavior (if mode is off or key doesn't match)
        insertText(character)
    }

    override func textWillChange(_ textInput: UITextInput?) {
        if let textInput = textInput as? UIInputView {
            // Keyboard will show
        }
    }

    override func textDidChange(_ textInput: UITextInput?) {
        // Optional: Handle text changes if needed
    }
}
