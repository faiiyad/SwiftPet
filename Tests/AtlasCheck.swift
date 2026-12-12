import Foundation
import ImageIO

let root = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex/pets")
let folders = try FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)
var checked = 0
for folder in folders {
    let url = folder.appendingPathComponent("spritesheet.webp")
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
          let sheet = CGImageSourceCreateImageAtIndex(source, 0, nil) else { continue }
    precondition(sheet.width == 1536 && (sheet.height == 1872 || sheet.height == 3536))
    let rows = sheet.height / 208
    for row in 0..<rows where row < 9 || row > 10 {
        for column in 0..<4 {
            precondition(sheet.cropping(to: CGRect(x: column * 192, y: row * 208, width: 192, height: 208)) != nil)
        }
    }
    if rows == 17 {
        for row in 9...10 {
            for column in 0..<8 {
                precondition(sheet.cropping(to: CGRect(x: column * 192, y: row * 208, width: 192, height: 208)) != nil)
            }
        }
    }
    checked += 1
}
precondition(checked > 0, "No downloaded pet sheets to check")
print("Checked \(checked) pet sheets")
