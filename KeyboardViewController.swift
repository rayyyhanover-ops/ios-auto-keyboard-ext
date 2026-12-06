import UIKit
import Foundation

class KeyboardViewController: UIInputViewController {

    @IBOutlet var nextKeyboardButton: UIButton!
    
    // Custom UI Elements
    private var menuButton: UIButton!
    private var dropdownMenu: UIView!
    private var modeLabel: UILabel!
    private var limitLabel: UILabel!
    private var leftArrow: UIButton!
    private var rightArrow: UIButton!
    
    // State
    var currentMode: Mode = .off
    var charLimit: Int = 5
    
    enum Mode {
        case off
        case alpha
        case num
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Create UI Programmatically for Speed & Simplicity
        createUI()
        
        // Initial State
        updateModeLabel()
    }

    private func createUI() {
        view.backgroundColor = UIColor.systemBackground
        
        // 1. Top Bar Background
        let topBar = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.width, height: 50))
        topBar.backgroundColor = UIColor.secondarySystemBackground
        view.addSubview(topBar)
        
        // 2. 3-Dot Menu Button
        menuButton = UIButton(type: .custom)
        menuButton.setTitle("⋮", for: .normal)
        menuButton.titleLabel?.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        menuButton.frame = CGRect(x: view.frame.width - 50, y: 10, width: 40, height: 30)
        menuButton.addTarget(self, action: #selector(toggleMenu), for: .touchUpInside)
        topBar.addSubview(menuButton)
        
        // 3. Dropdown Menu Container
        dropdownMenu = UIView(frame: CGRect(x: view.frame.width - 220, y: 50, width: 210, height: 250))
        dropdownMenu.backgroundColor = UIColor.white
        dropdownMenu.layer.cornerRadius = 12
        dropdownMenu.layer.shadowColor = UIColor.black.cgColor
        dropdownMenu.layer.shadowOffset = CGSize(width: 0, height: 2)
        dropdownMenu.layer.shadowOpacity = 0.2
        dropdownMenu.isHidden = true
        
        // Menu Items
        let alphaBtn = createMenuItem(title: "Auto Alpha", action: #selector(setAlphaMode))
        let numBtn = createMenuItem(title: "Auto Number", action: #selector(setNumMode))
        
        // Limit Controls
        limitLabel = UILabel(frame: CGRect(x: 10, y: 140, width: 190, height: 20))
        limitLabel.text = "Limit: 5"
        limitLabel.textAlignment = .center
        dropdownMenu.addSubview(limitLabel)
        
        leftArrow = createSmallButton(title: "<", action: #selector(decreaseLimit))
        rightArrow = createSmallButton(title: ">", action: #selector(increaseLimit))
        
        let arrowContainer = UIView(frame: CGRect(x: 10, y: 170, width: 190, height: 40))
        leftArrow.frame = CGRect(x: 10, y: 0, width: 40, height: 40)
        rightArrow.frame = CGRect(x: 140, y: 0, width: 40, height: 40)
        arrowContainer.addSubview(leftArrow)
        arrowContainer.addSubview(rightArrow)
        dropdownMenu.addSubview(arrowContainer)
        
        dropdownMenu.addSubview(alphaBtn)
        dropdownMenu.addSubview(numBtn)
        view.addSubview(dropdownMenu)
        
        // 4. Keyboard Keys Area (Simulated Grid)
        let keysView = UIView(frame: CGRect(x: 0, y: 50, width: view.frame.width, height: view.frame.height - 50))
        keysView.backgroundColor = UIColor.systemBackground
        view.addSubview(keysView)
        
        // Add simple grid of keys for demo
        addKeysToView(keysView)
    }
    
    private func createMenuItem(title: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .custom)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        btn.frame = CGRect(x: 0, y: 0, width: 210, height: 45)
        btn.addTarget(self, action: action, for: .touchUpInside)
        // Separator line
        let separator = UIView(frame: CGRect(x: 0, y: 44, width: 210, height: 1))
        separator.backgroundColor = UIColor.lightGray
        btn.addSubview(separator)
        return btn
    }
    
    private func createSmallButton(title: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 20)
        btn.backgroundColor = UIColor.systemGray5
        return btn
    }

    private func addKeysToView(_ parent: UIView) {
        let keys = ["Q","W","E","R","T","Y","U","I","O","P",
                    "A","S","D","F","G","H","J","K","L",
                    "Z","X","C","V","B","N","M"]
        
        var index = 0
        for row in 0..<3 {
            let y = CGFloat(row * 55) + 10
            let startOffset = (row == 1) ? 20 : ((row == 2) ? 40 : 0)
            
            for col in 0..<10 {
                if index < keys.count {
                    let keyBtn = UIButton(type: .system)
                    keyBtn.setTitle(keys[index], for: .normal)
                    keyBtn.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
                    keyBtn.backgroundColor = UIColor.white
                    keyBtn.layer.borderWidth = 1
                    keyBtn.layer.borderColor = UIColor.lightGray.cgColor
                    keyBtn.layer.cornerRadius = 8
                    
                    let width = (row == 0 && col == 9) ? 60 : 35 // Wider P or last key
                    keyBtn.frame = CGRect(x: CGFloat(col * 35) + startOffset, y: y, width: width, height: 45)
                    
                    // Tag to identify if it's alpha or num
                    let isAlpha = keys[index].first?.isLetter ?? false
                    keyBtn.tag = isAlpha ? 1 : 0
                    
                    keyBtn.addTarget(self, action: #selector(keyTapped(_:)), for: .touchUpInside)
                    parent.addSubview(keyBtn)
                    
                    index += 1
                }
            }
        }
        
        // Space Bar
        let spaceBtn = UIButton(type: .system)
        spaceBtn.setTitle("Space", for: .normal)
        spaceBtn.frame = CGRect(x: 0, y: 175, width: view.frame.width - 20, height: 45)
        spaceBtn.backgroundColor = UIColor.systemGray5
        parent.addSubview(spaceBtn)
    }

    // --- Actions ---

    @objc func toggleMenu() {
        dropdownMenu.isHidden = !dropdownMenu.isHidden
    }

    @objc func setAlphaMode() {
        currentMode = .alpha
        updateModeLabel()
        dropdownMenu.isHidden = true
    }

    @objc func setNumMode() {
        currentMode = .num
        updateModeLabel()
        dropdownMenu.isHidden = true
    }

    @objc func decreaseLimit() {
        if charLimit > 1 {
            charLimit -= 1
            updateModeLabel()
        }
    }

    @objc func increaseLimit() {
        if charLimit < 20 {
            charLimit += 1
            updateModeLabel()
        }
    }

    private func updateModeLabel() {
        let modeStr = currentMode == .off ? "OFF" : (currentMode == .alpha ? "ALPHA" : "NUM")
        limitLabel.text = "Mode: \(modeStr) | Limit: \(charLimit)"
        
        // Highlight selected menu item visually (simple color change)
        if currentMode == .alpha {
            // In a real app, you'd toggle images/colors of menu items
        } else if currentMode == .num {
            // ...
        }
    }

    @objc func keyTapped(_ sender: UIButton) {
        let character = (sender.title(for: .normal) ?? "")
        
        // Auto Send Logic
        if currentMode != .off {
            // Check if the key matches the mode
            let isAlpha = sender.tag == 1
            let isNum = !isAlpha
            
            var shouldSend = false
            
            if currentMode == .alpha && isAlpha {
                shouldSend = true
            } else if currentMode == .num && isNum {
                shouldSend = true
            }
            
            if shouldSend {
                // Auto Send: Insert character and commit immediately
                insertText(character)
                // Optional: Haptic Feedback
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
                
                // Visual feedback on key
                sender.backgroundColor = UIColor.systemGreen
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    sender.backgroundColor = UIColor.white
                }
                return
            }
        }
        
        // Standard Behavior (if not auto-sending or mode is off)
        insertText(character)
    }

    override func textWillChange(_ textInput: UITextInput?) {
        if let textInput = textInput as? UIInputView {
            // The keyboard is about to show.
        }
    }

    override func textDidChange(_ textInput: UITextInput?) {
        let nextKeyboardButton = self.nextKeyboardButton
        if #available(iOS 10.0, *) {
            nextKeyboardButton?.backgroundColor = .systemBackground
        } else {
            nextKeyboardButton?.backgroundColor = .white
        }
    }

    @objc func nextAction(_ sender: UIButton) {
        advanceToNextInputMode()
    }
}
