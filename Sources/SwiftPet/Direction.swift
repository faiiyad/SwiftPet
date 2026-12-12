import Foundation

func dragAction(dx: CGFloat, dy: CGFloat, rows: Int) -> Int {
    if abs(dx) >= abs(dy) { return dx > 0 ? 1 : 2 }
    return rows == 17 ? (dy > 0 ? 10 : 11) : 0
}

struct DirectionBuffer {
    private var pending: Int?
    private var distance: CGFloat = 0

    mutating func update(dx: CGFloat, dy: CGFloat, rows: Int, current: Int) -> Int? {
        let action = dragAction(dx: dx, dy: dy, rows: rows)
        if action == current {
            pending = nil
            distance = 0
            return nil
        }
        if pending != action { pending = action; distance = 0 }
        distance += hypot(dx, dy)
        if distance < 6 { return nil }
        pending = nil
        distance = 0
        return action
    }
}
