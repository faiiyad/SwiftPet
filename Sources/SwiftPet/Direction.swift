import Foundation

func dragAction(dx: CGFloat, dy: CGFloat, rows: Int) -> Int {
    if abs(dx) >= abs(dy) { return dx > 0 ? 1 : 2 }
    return rows == 17 ? (dy > 0 ? 10 : 11) : 0
}
