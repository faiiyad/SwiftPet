import AppKit
import ImageIO
import Darwin

private struct Pet: Decodable {
    let id: String
    let displayName: String
    let spritesheetPath: String
}

private struct Character {
    let pet: Pet
    let url: URL
    let rows: Int
}

private let actions = [
    "Idle", "Run right", "Run left", "Wave", "Jump", "Failed",
    "Waiting", "Working", "Review", "Look around", "Run up", "Run down",
    "Run up right", "Run up left", "Run down right", "Run down left"
]
private let petScales: [CGFloat] = [0.42, 0.6]

private final class PetView: NSView {
    var image: CGImage?
    var onClick: (() -> Void)?
    var onRelease: (() -> Void)?
    var onDrag: ((NSPoint, CGFloat, CGFloat) -> Void)?
    private var dragStart: NSPoint?
    private var lastDragLocation: NSPoint?
    private var grabOffset: NSPoint?
    private var didDrag = false

    override var isOpaque: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        guard let image, let context = NSGraphicsContext.current?.cgContext else { return }
        context.interpolationQuality = .high
        context.draw(image, in: bounds)
    }

    override func mouseDown(with event: NSEvent) {
        dragStart = event.window?.convertPoint(toScreen: event.locationInWindow)
        lastDragLocation = dragStart
        grabOffset = event.locationInWindow
        didDrag = false
    }

    override func mouseDragged(with event: NSEvent) {
        guard let dragStart, let lastDragLocation, let grabOffset else { return }
        guard let location = event.window?.convertPoint(toScreen: event.locationInWindow) else { return }
        guard didDrag || hypot(location.x - dragStart.x, location.y - dragStart.y) > 8 else { return }
        didDrag = true
        onDrag?(NSPoint(x: location.x - grabOffset.x, y: location.y - grabOffset.y), location.x - lastDragLocation.x, location.y - lastDragLocation.y)
        self.lastDragLocation = location
    }

    override func mouseUp(with event: NSEvent) {
        if didDrag { onRelease?() } else { onClick?() }
        dragStart = nil
        lastDragLocation = nil
        grabOffset = nil
    }
}

private final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let view = PetView(frame: NSRect(x: 0, y: 0, width: 192 * petScales[1], height: 208 * petScales[1]))
    private var panel: NSPanel!
    private var status: NSStatusItem!
    private var characters: [Character] = []
    private var sheet: CGImage?
    private var selected = 0
    private var selectedSize = 1
    private var row = 0
    private var frame = 0
    private var directionBuffer = DirectionBuffer()
    private var timer: Timer?
    private var returnTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        if let savedSize = UserDefaults.standard.object(forKey: "selectedSize") as? Int,
           petScales.indices.contains(savedSize) { selectedSize = savedSize }
        view.setFrameSize(NSSize(width: 192 * petScales[selectedSize], height: 208 * petScales[selectedSize]))
        panel = NSPanel(contentRect: view.bounds, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.contentView = view
        if let screen = NSScreen.main {
            panel.setFrameOrigin(NSPoint(x: screen.visibleFrame.maxX - view.bounds.width - 12, y: screen.visibleFrame.minY + 12))
        }
        view.onClick = { [weak self] in self?.play(3) }
        view.onRelease = { [weak self] in
            self?.directionBuffer = DirectionBuffer()
            self?.play(0)
        }
        view.onDrag = { [weak self] origin, dx, dy in
            guard let self else { return }
            if dx == 0 && dy == 0 { return }
            let rows = self.characters.indices.contains(self.selected) ? self.characters[self.selected].rows : 9
            if let action = self.directionBuffer.update(dx: dx, dy: dy, rows: rows, current: self.row >= 11 ? self.row - 1 : self.row) {
                self.play(action)
            }
            if self.row != 0 { self.scheduleIdle(after: 0.45) }
            self.panel.setFrameOrigin(origin)
        }

        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        status.button?.image = makeStatusIcon()
        status.button?.setAccessibilityLabel("SwiftPet")
        let menu = NSMenu()
        menu.delegate = self
        status.menu = menu
        loadCharacters()
        if !characters.isEmpty {
            let savedID = UserDefaults.standard.string(forKey: "selectedPet")
            select(characters.firstIndex { $0.pet.id == savedID } ?? 0)
        }
    }

    private func loadCharacters() {
        let root = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex/pets", isDirectory: true)
        let folders = (try? FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)) ?? []
        characters = folders.compactMap { folder in
            guard let data = try? Data(contentsOf: folder.appendingPathComponent("pet.json")),
                  let pet = try? JSONDecoder().decode(Pet.self, from: data),
                  !pet.id.isEmpty, !pet.displayName.isEmpty,
                  pet.spritesheetPath == "spritesheet.webp",
                  let source = CGImageSourceCreateWithURL(folder.appendingPathComponent(pet.spritesheetPath) as CFURL, nil),
                  let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                  let width = properties[kCGImagePropertyPixelWidth] as? Int,
                  let height = properties[kCGImagePropertyPixelHeight] as? Int,
                  width == 1536, height == 1872 || height == 3536
            else { return nil }
            return Character(pet: pet, url: folder.appendingPathComponent(pet.spritesheetPath), rows: height / 208)
        }.sorted { $0.pet.displayName.localizedStandardCompare($1.pet.displayName) == .orderedAscending }
    }

    private func select(_ index: Int) {
        guard characters.indices.contains(index),
              let source = CGImageSourceCreateWithURL(characters[index].url as CFURL, nil),
              let loaded = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return }
        sheet = loaded
        selected = index
        UserDefaults.standard.set(characters[index].pet.id, forKey: "selectedPet")
        row = 0
        frame = 0
        render()
        panel.orderFrontRegardless()
        timer?.invalidate()
        let next = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.frame = (self.frame + 1) % (self.row == 9 ? 16 : 4)
            self.render()
        }
        timer = next
        RunLoop.main.add(next, forMode: .common)
    }

    private func render() {
        guard characters.indices.contains(selected) else { return }
        guard let sheet else { return }
        let imageRow = row == 9 ? 9 + frame / 8 : row
        let column = row == 9 ? frame % 8 : frame
        // CGImage cropping uses top-left coordinates, matching the pet atlas contract.
        guard let image = sheet.cropping(to: CGRect(x: column * 192, y: imageRow * 208, width: 192, height: 208)) else { return }
        view.image = image
        view.needsDisplay = true
    }

    private func play(_ requestedRow: Int) {
        guard characters.indices.contains(selected) else { return }
        let rows = characters[selected].rows
        row = requestedRow == 9 ? (rows == 17 ? 9 : 0) : requestedRow >= 10 ? requestedRow + 1 : requestedRow
        if row >= rows { row = 0 }
        frame = 0
        render()
        returnTimer?.invalidate()
        if row != 0 { scheduleIdle(after: row == 9 ? 4.0 : 1.5) }
    }

    private func scheduleIdle(after delay: TimeInterval) {
        returnTimer?.invalidate()
        let next = Timer(timeInterval: delay, repeats: false) { [weak self] _ in self?.play(0) }
        returnTimer = next
        RunLoop.main.add(next, forMode: .common)
    }

    func menuWillOpen(_ menu: NSMenu) {
        menu.removeAllItems()
        let pets = NSMenu()
        for (index, character) in characters.enumerated() {
            let item = NSMenuItem(title: character.pet.displayName, action: #selector(choose(_:)), keyEquivalent: "")
            item.target = self
            item.tag = index
            item.state = index == selected ? .on : .off
            pets.addItem(item)
        }
        if characters.isEmpty { pets.addItem(withTitle: "No pets in ~/.codex/pets", action: nil, keyEquivalent: "") }
        menu.addItem(NSMenuItem(title: "Character", action: nil, keyEquivalent: ""))
        menu.items.last?.submenu = pets

        let animations = NSMenu()
        if characters.indices.contains(selected) {
            for action in 0..<actions.count where action < 9 || characters[selected].rows == 17 {
                let item = NSMenuItem(title: actions[action], action: #selector(chooseAnimation(_:)), keyEquivalent: "")
                item.target = self
                item.tag = action
                animations.addItem(item)
            }
        }
        menu.addItem(NSMenuItem(title: "Animations", action: nil, keyEquivalent: ""))
        menu.items.last?.submenu = animations

        let sizes = NSMenu()
        for (index, title) in ["Mini", "Normal"].enumerated() {
            let item = NSMenuItem(title: title, action: #selector(chooseSize(_:)), keyEquivalent: "")
            item.target = self
            item.tag = index
            item.state = index == selectedSize ? .on : .off
            sizes.addItem(item)
        }
        menu.addItem(NSMenuItem(title: "Size", action: nil, keyEquivalent: ""))
        menu.items.last?.submenu = sizes

        var usage = rusage_info_v4()
        let result = withUnsafeMutablePointer(to: &usage) { pointer in
            pointer.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) {
                proc_pid_rusage(getpid(), RUSAGE_INFO_V4, $0)
            }
        }
        let megabytes = result == 0 ? Int(usage.ri_resident_size / 1_048_576) : 0
        menu.addItem(withTitle: "RAM: \(megabytes) MB", action: nil, keyEquivalent: "")
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Exit SwiftPet", action: #selector(exit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
    }

    @objc private func choose(_ sender: NSMenuItem) { select(sender.tag) }
    @objc private func chooseAnimation(_ sender: NSMenuItem) { play(sender.tag) }
    @objc private func chooseSize(_ sender: NSMenuItem) {
        guard petScales.indices.contains(sender.tag) else { return }
        selectedSize = sender.tag
        UserDefaults.standard.set(selectedSize, forKey: "selectedSize")
        let scale = petScales[selectedSize]
        panel.setContentSize(NSSize(width: 192 * scale, height: 208 * scale))
        view.needsDisplay = true
    }
    @objc private func exit() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
private let delegate = App()
app.delegate = delegate
app.run()
