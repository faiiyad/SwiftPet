import Foundation

@main struct DirectionCheck {
    static func main() {
        precondition(dragAction(dx: -10, dy: 0, rows: 9) == 2)
        precondition(dragAction(dx: 10, dy: 0, rows: 9) == 1)
        precondition(dragAction(dx: 0, dy: 10, rows: 17) == 10)
        precondition(dragAction(dx: 0, dy: -10, rows: 17) == 11)
        precondition(dragAction(dx: 0, dy: 10, rows: 9) == 0)
    }
}
