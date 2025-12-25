//
//  GameScene.swift
//  EggShooter
//

import SpriteKit
import SwiftUI

protocol GameSceneDelegate: AnyObject {
    func gameDidWin(score: Int)
    func gameDidLose(score: Int)
    func scoreDidUpdate(score: Int)
    func shotsDidUpdate(shots: Int)
}

class GameScene: SKScene {

    var gameDelegate: GameSceneDelegate?

    private var level: Level
    private var grid: [[EggNode?]] = []
    private var allEggs: [EggNode] = []
    private var currentEgg: EggNode?
    private var nextEggType: EggType = .egg1
    private var chickenNode: SKSpriteNode?
    private var aimLine: SKShapeNode?
    private var dangerLine: SKShapeNode?

    private var score: Int = 0
    private var shotsUntilDrop: Int
    private var totalShots: Int = 0
    private var isGameOver = false
    private var isShooting = false

    private var gridRows = 15
    private let gridCols = 9
    private var eggSize: CGFloat = 40
    private var gridStartY: CGFloat = 0
    private var dangerLineY: CGFloat = 0
    private var rowHeight: CGFloat = 0

    init(level: Level, size: CGSize) {
        self.level = level
        self.shotsUntilDrop = level.shotsBeforeDrop
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.1, green: 0.1, blue: 0.3, alpha: 1.0)

        setupPhysics()
        calculateGridDimensions()
        setupBackground()
        setupDangerLine()
        setupChicken()
        setupGrid()
        setupCurrentEgg()
        prepareNextEgg()

        AudioManager.shared.playBackgroundMusic()
    }

    override func willMove(from view: SKView) {
        AudioManager.shared.stopBackgroundMusic()
    }

    private func setupPhysics() {
        physicsWorld.gravity = CGVector(dx: 0, dy: 0)
        physicsWorld.contactDelegate = self

        let boundary = SKPhysicsBody(edgeLoopFrom: frame)
        boundary.friction = 0
        boundary.restitution = 1
        boundary.categoryBitMask = PhysicsCategory.wall
        boundary.collisionBitMask = PhysicsCategory.shootingEgg
        physicsBody = boundary
    }

    private func calculateGridDimensions() {
        eggSize = size.width / CGFloat(gridCols + 1)
        rowHeight = eggSize * 0.85

        let hudHeight = size.height * 0.15
        gridStartY = size.height - hudHeight - 20

        dangerLineY = size.height * 0.35

        let availableSpace = gridStartY - dangerLineY
        gridRows = max(8, Int(availableSpace / rowHeight) + 2)
    }

    private func setupBackground() {
        let background = SKSpriteNode(imageNamed: "GameBackground")
        background.position = CGPoint(x: size.width / 2, y: size.height / 2)
        background.zPosition = -10

        let scaleX = size.width / background.size.width
        let scaleY = size.height / background.size.height
        let scale = max(scaleX, scaleY)
        background.setScale(scale)

        addChild(background)
    }

    private func setupDangerLine() {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: dangerLineY))
        path.addLine(to: CGPoint(x: size.width, y: dangerLineY))

        dangerLine = SKShapeNode(path: path)
        dangerLine?.strokeColor = .red
        dangerLine?.lineWidth = 3
        dangerLine?.glowWidth = 5
        dangerLine?.zPosition = 5

        if let line = dangerLine {
            addChild(line)
        }

        let warningLabel = SKLabelNode(text: "DANGER ZONE")
        warningLabel.fontName = "AvenirNext-Bold"
        warningLabel.fontSize = 14
        warningLabel.fontColor = .red
        warningLabel.position = CGPoint(x: size.width / 2, y: dangerLineY - 20)
        warningLabel.zPosition = 5
        addChild(warningLabel)
    }

    private func setupChicken() {
        let avatarImages = ["Chicken1", "Chicken2"]
        let selectedAvatar = UserDefaultsManager.shared.selectedAvatar
        let chickenImage = avatarImages[selectedAvatar % avatarImages.count]

        chickenNode = SKSpriteNode(imageNamed: chickenImage)
        chickenNode?.size = CGSize(width: 120, height: 120)
        chickenNode?.position = CGPoint(x: size.width / 2, y: 80)
        chickenNode?.zPosition = 10

        if let chicken = chickenNode {
            addChild(chicken)
        }
    }

    private func setupGrid() {
        grid = Array(repeating: Array(repeating: nil, count: gridCols), count: gridRows)
        allEggs = []

        let initialRows = min(3 + (level.number / 3), 5)

        for row in 0..<initialRows {
            for col in 0..<gridCols {
                let isOddRow = row % 2 == 1
                let maxCols = isOddRow ? gridCols - 1 : gridCols

                if col < maxCols {
                    let eggType = EggType.basicEggs.randomElement() ?? .egg1
                    let egg = createEggNode(type: eggType, row: row, col: col)
                    grid[row][col] = egg
                    allEggs.append(egg)
                    addChild(egg)
                }
            }
        }
    }

    private func setupCurrentEgg() {
        let eggType = generateEggType()
        currentEgg = createEggNode(type: eggType, row: -1, col: -1)
        currentEgg?.position = CGPoint(x: size.width / 2, y: 150)
        currentEgg?.zPosition = 15

        if let egg = currentEgg {
            addChild(egg)
        }
    }

    private func prepareNextEgg() {
        nextEggType = generateEggType()
    }

    private func createEggNode(type: EggType, row: Int, col: Int) -> EggNode {
        let egg = EggNode(type: type, size: CGSize(width: eggSize, height: eggSize))
        egg.gridRow = row
        egg.gridCol = col

        if row >= 0 && col >= 0 {
            egg.position = positionForGridCell(row: row, col: col)
        }

        return egg
    }

    private func positionForGridCell(row: Int, col: Int) -> CGPoint {
        let isOddRow = row % 2 == 1
        let xOffset: CGFloat = isOddRow ? eggSize / 2 : 0

        let x = eggSize / 2 + CGFloat(col) * eggSize + xOffset + 20
        let y = gridStartY - CGFloat(row) * rowHeight

        return CGPoint(x: x, y: y)
    }

    private func generateEggType() -> EggType {
        let availableBonusEggs = UserDefaultsManager.shared.getAvailableBonusEggs()

        if !availableBonusEggs.isEmpty && Double.random(in: 0...1) < 0.15 {
            return availableBonusEggs.randomElement() ?? .egg1
        }

        return EggType.basicEggs.randomElement() ?? .egg1
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, !isGameOver, !isShooting else { return }

        let location = touch.location(in: self)
        updateAimLine(to: location)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, !isGameOver, !isShooting else { return }

        let location = touch.location(in: self)
        updateAimLine(to: location)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, !isGameOver, !isShooting else { return }

        let location = touch.location(in: self)

        if location.y > 200 {
            shoot(toward: location)
        }

        aimLine?.removeFromParent()
        aimLine = nil
    }

    private func updateAimLine(to location: CGPoint) {
        aimLine?.removeFromParent()

        guard let currentPos = currentEgg?.position, location.y > 200 else { return }

        let path = CGMutablePath()
        path.move(to: currentPos)
        path.addLine(to: location)

        aimLine = SKShapeNode(path: path)
        aimLine?.strokeColor = .white
        aimLine?.lineWidth = 2
        aimLine?.alpha = 0.7
        aimLine?.zPosition = 20

        if let line = aimLine {
            addChild(line)
        }
    }

    private func shoot(toward target: CGPoint) {
        guard let egg = currentEgg else { return }

        isShooting = true
        totalShots += 1
        gameDelegate?.shotsDidUpdate(shots: shotsUntilDrop)

        AudioManager.shared.vibrate(.light)

        let direction = CGVector(
            dx: target.x - egg.position.x,
            dy: target.y - egg.position.y
        )
        let length = sqrt(direction.dx * direction.dx + direction.dy * direction.dy)

        eggVelocity = CGVector(
            dx: direction.dx / length * eggSpeed,
            dy: direction.dy / length * eggSpeed
        )

        chickenNode?.run(SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 0.1),
            SKAction.scale(to: 1.0, duration: 0.1)
        ]))
    }

    private var eggVelocity: CGVector = .zero
    private let eggSpeed: CGFloat = 800

    private func snapEggToGrid(_ egg: EggNode) {
        eggVelocity = .zero

        let (row, col) = findNearestGridPosition(for: egg.position)

        guard row >= 0 && row < gridRows && col >= 0 && col < gridCols else {
            if egg.position.y < dangerLineY {
                gameOver(won: false)
            }
            egg.removeFromParent()
            setupNextShot()
            return
        }

        if grid[row][col] != nil {
            if let (altRow, altCol) = findAlternativePosition(near: row, col: col) {
                placeEggInGrid(egg, row: altRow, col: altCol)
            } else {
                egg.removeFromParent()
            }
        } else {
            placeEggInGrid(egg, row: row, col: col)
        }

        setupNextShot()
    }

    private func placeEggInGrid(_ egg: EggNode, row: Int, col: Int) {
        egg.gridRow = row
        egg.gridCol = col
        grid[row][col] = egg
        allEggs.append(egg)

        let targetPos = positionForGridCell(row: row, col: col)
        egg.run(SKAction.move(to: targetPos, duration: 0.1)) { [weak self] in
            guard let self = self else { return }

            if targetPos.y < self.dangerLineY {
                self.gameOver(won: false)
                return
            }

            self.handleEggPlacement(egg)
        }
    }

    private func findNearestGridPosition(for position: CGPoint) -> (Int, Int) {
        var minDistance: CGFloat = .infinity
        var nearestRow = 0
        var nearestCol = 0

        for row in 0..<gridRows {
            let isOddRow = row % 2 == 1
            let maxCols = isOddRow ? gridCols - 1 : gridCols

            for col in 0..<maxCols {
                let cellPos = positionForGridCell(row: row, col: col)
                let distance = hypot(position.x - cellPos.x, position.y - cellPos.y)

                if distance < minDistance {
                    minDistance = distance
                    nearestRow = row
                    nearestCol = col
                }
            }
        }

        return (nearestRow, nearestCol)
    }

    private func findAlternativePosition(near row: Int, col: Int) -> (Int, Int)? {
        let neighbors = getNeighbors(row: row, col: col)

        for (nRow, nCol) in neighbors {
            if nRow >= 0 && nRow < gridRows && nCol >= 0 && nCol < gridCols {
                if grid[nRow][nCol] == nil {
                    return (nRow, nCol)
                }
            }
        }
        return nil
    }

    private func getNeighbors(row: Int, col: Int) -> [(Int, Int)] {
        let isOddRow = row % 2 == 1

        if isOddRow {
            return [
                (row - 1, col), (row - 1, col + 1),
                (row, col - 1), (row, col + 1),
                (row + 1, col), (row + 1, col + 1)
            ]
        } else {
            return [
                (row - 1, col - 1), (row - 1, col),
                (row, col - 1), (row, col + 1),
                (row + 1, col - 1), (row + 1, col)
            ]
        }
    }

    private func handleEggPlacement(_ egg: EggNode) {
        if egg.eggType.isBonus {
            handleBonusEgg(egg)
            return
        }

        let matches = findMatches(for: egg)

        if matches.count >= 3 {
            removeEggs(matches)

            let floating = findFloatingEggs()
            if !floating.isEmpty {
                removeEggs(floating, isFloating: true)
            }

            checkWinCondition()
        } else {
            updateShotsCounter()
        }
    }

    private func findMatches(for egg: EggNode) -> [EggNode] {
        var matches: Set<EggNode> = [egg]
        var toCheck: [EggNode] = [egg]

        while !toCheck.isEmpty {
            let current = toCheck.removeFirst()

            for neighbor in allEggs {
                guard neighbor.eggType == current.eggType,
                      !matches.contains(neighbor) else { continue }

                let distance = hypot(current.position.x - neighbor.position.x, current.position.y - neighbor.position.y)
                if distance < eggSize * 1.2 {
                    matches.insert(neighbor)
                    toCheck.append(neighbor)
                }
            }
        }

        return Array(matches)
    }

    private func findFloatingEggs() -> [EggNode] {
        var connected: Set<EggNode> = []
        var toCheck: [EggNode] = []

        for egg in allEggs where egg.gridRow == 0 {
            connected.insert(egg)
            toCheck.append(egg)
        }

        while !toCheck.isEmpty {
            let current = toCheck.removeFirst()

            for egg in allEggs {
                guard !connected.contains(egg) else { continue }

                let distance = hypot(current.position.x - egg.position.x, current.position.y - egg.position.y)
                if distance < eggSize * 1.2 {
                    connected.insert(egg)
                    toCheck.append(egg)
                }
            }
        }

        var floating: [EggNode] = []
        for egg in allEggs {
            if !connected.contains(egg) {
                floating.append(egg)
            }
        }

        return floating
    }

    private func removeEggs(_ eggs: [EggNode], isFloating: Bool = false) {
        guard !eggs.isEmpty else { return }

        AudioManager.shared.vibrate(.medium)

        let basePoints = isFloating ? 15 : 10
        var totalPoints = eggs.count * basePoints

        if eggs.count > 3 {
            totalPoints += (eggs.count - 3) * 5
        }

        score += totalPoints
        gameDelegate?.scoreDidUpdate(score: score)

        for egg in eggs {
            if egg.gridRow >= 0 && egg.gridRow < gridRows && egg.gridCol >= 0 && egg.gridCol < gridCols {
                grid[egg.gridRow][egg.gridCol] = nil
            }

            allEggs.removeAll { $0 === egg }

            let explosionAction = SKAction.group([
                SKAction.scale(to: 1.5, duration: 0.15),
                SKAction.fadeOut(withDuration: 0.15)
            ])

            if isFloating {
                let fallAction = SKAction.sequence([
                    SKAction.group([
                        SKAction.moveBy(x: 0, y: -200, duration: 0.5),
                        SKAction.fadeOut(withDuration: 0.5),
                        SKAction.rotate(byAngle: .pi, duration: 0.5)
                    ]),
                    SKAction.removeFromParent()
                ])
                egg.run(fallAction)
            } else {
                egg.run(SKAction.sequence([explosionAction, SKAction.removeFromParent()]))
            }
        }
    }

    private func handleBonusEgg(_ egg: EggNode) {
        switch egg.eggType {
        case .eggLine:
            handleLineEgg(egg)
        case .eggBlow:
            handleBombEgg(egg)
        case .eggColor:
            handleColorEgg(egg)
        default:
            break
        }
    }

    private func handleLineEgg(_ egg: EggNode) {
        AudioManager.shared.vibrate(.heavy)

        var eggsToRemove: [EggNode] = []

        let row = egg.gridRow
        for col in 0..<gridCols {
            if let targetEgg = grid[row][col] {
                eggsToRemove.append(targetEgg)
            }
        }

        eggsToRemove.append(egg)
        removeEggs(eggsToRemove)

        let floating = findFloatingEggs()
        if !floating.isEmpty {
            removeEggs(floating, isFloating: true)
        }

        checkWinCondition()
    }

    private func handleBombEgg(_ egg: EggNode) {
        AudioManager.shared.vibrate(.heavy)

        var eggsToRemove: [EggNode] = [egg]
        let radius = 2

        createExplosionEffect(at: egg.position)

        for row in max(0, egg.gridRow - radius)...min(gridRows - 1, egg.gridRow + radius) {
            for col in max(0, egg.gridCol - radius)...min(gridCols - 1, egg.gridCol + radius) {
                if let targetEgg = grid[row][col] {
                    let distance = abs(row - egg.gridRow) + abs(col - egg.gridCol)
                    if distance <= radius {
                        eggsToRemove.append(targetEgg)
                    }
                }
            }
        }

        removeEggs(eggsToRemove)

        let floating = findFloatingEggs()
        if !floating.isEmpty {
            removeEggs(floating, isFloating: true)
        }

        checkWinCondition()
    }

    private func createExplosionEffect(at position: CGPoint) {
        let explosionNode = SKShapeNode(circleOfRadius: 10)
        explosionNode.position = position
        explosionNode.fillColor = .orange
        explosionNode.strokeColor = .red
        explosionNode.lineWidth = 3
        explosionNode.zPosition = 100
        addChild(explosionNode)

        let expandAction = SKAction.scale(to: 8, duration: 0.3)
        let fadeAction = SKAction.fadeOut(withDuration: 0.3)
        let groupAction = SKAction.group([expandAction, fadeAction])
        let removeAction = SKAction.removeFromParent()

        explosionNode.run(SKAction.sequence([groupAction, removeAction]))

        for _ in 0..<8 {
            let particle = SKShapeNode(circleOfRadius: 5)
            particle.position = position
            particle.fillColor = [.orange, .yellow, .red].randomElement() ?? .orange
            particle.strokeColor = .clear
            particle.zPosition = 99
            addChild(particle)

            let randomAngle = CGFloat.random(in: 0...(2 * .pi))
            let distance: CGFloat = CGFloat.random(in: 80...120)
            let dx = cos(randomAngle) * distance
            let dy = sin(randomAngle) * distance

            let moveAction = SKAction.moveBy(x: dx, y: dy, duration: 0.4)
            let scaleAction = SKAction.scale(to: 0.1, duration: 0.4)
            let fadeAction = SKAction.fadeOut(withDuration: 0.4)
            let group = SKAction.group([moveAction, scaleAction, fadeAction])

            particle.run(SKAction.sequence([group, SKAction.removeFromParent()]))
        }
    }

    private func handleColorEgg(_ egg: EggNode) {
        AudioManager.shared.vibrate(.heavy)

        let neighbors = getNeighbors(row: egg.gridRow, col: egg.gridCol)
        var targetType: EggType?

        for (nRow, nCol) in neighbors {
            if nRow >= 0 && nRow < gridRows && nCol >= 0 && nCol < gridCols {
                if let neighbor = grid[nRow][nCol], !neighbor.eggType.isBonus {
                    targetType = neighbor.eggType
                    break
                }
            }
        }

        guard let colorToRemove = targetType else {
            egg.removeFromParent()
            setupNextShot()
            return
        }

        var eggsToRemove: [EggNode] = [egg]

        for row in 0..<gridRows {
            for col in 0..<gridCols {
                if let targetEgg = grid[row][col], targetEgg.eggType == colorToRemove {
                    eggsToRemove.append(targetEgg)
                }
            }
        }

        removeEggs(eggsToRemove)

        let floating = findFloatingEggs()
        if !floating.isEmpty {
            removeEggs(floating, isFloating: true)
        }

        checkWinCondition()
    }

    private func updateShotsCounter() {
        shotsUntilDrop -= 1
        gameDelegate?.shotsDidUpdate(shots: shotsUntilDrop)

        if shotsUntilDrop <= 0 {
            dropGrid()
            shotsUntilDrop = level.shotsBeforeDrop
        }
    }

    private func dropGrid() {
        var newGrid: [[EggNode?]] = Array(repeating: Array(repeating: nil, count: gridCols), count: gridRows)
        var shouldGameOver = false

        for egg in allEggs {
            let newRow = egg.gridRow + 1
            let col = egg.gridCol

            let newPos = positionForGridCell(row: newRow, col: col)

            if newPos.y < dangerLineY {
                shouldGameOver = true
            }

            egg.gridRow = newRow
            egg.run(SKAction.move(to: newPos, duration: 0.3))

            if newRow >= 0 && newRow < gridRows && col >= 0 && col < gridCols {
                newGrid[newRow][col] = egg
            }
        }

        grid = newGrid

        if shouldGameOver {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
                self?.gameOver(won: false)
            }
        } else {
            addNewTopRow()
        }
    }

    private func addNewTopRow() {
        for col in 0..<gridCols {
            if Double.random(in: 0...1) < 0.7 {
                let eggType = EggType.basicEggs.randomElement() ?? .egg1
                let egg = createEggNode(type: eggType, row: 0, col: col)
                grid[0][col] = egg
                allEggs.append(egg)

                egg.alpha = 0
                addChild(egg)
                egg.run(SKAction.fadeIn(withDuration: 0.3))
            }
        }
    }

    private func checkDangerLine() {
        for egg in allEggs {
            if egg.position.y < dangerLineY {
                gameOver(won: false)
                return
            }
        }
    }

    private func checkWinCondition() {
        if score >= level.targetScore || allEggs.isEmpty {
            gameOver(won: true)
        }
    }

    private func setupNextShot() {
        isShooting = false
        eggVelocity = .zero

        currentEgg = createEggNode(type: nextEggType, row: -1, col: -1)
        currentEgg?.position = CGPoint(x: size.width / 2, y: 150)
        currentEgg?.zPosition = 15
        currentEgg?.alpha = 0

        if let egg = currentEgg {
            addChild(egg)
            egg.run(SKAction.fadeIn(withDuration: 0.2))
        }

        prepareNextEgg()
    }

    private func gameOver(won: Bool) {
        guard !isGameOver else { return }
        isGameOver = true

        AudioManager.shared.vibrate(won ? .success : .error)

        if won {
            let levelBonus = level.number * 100
            score += levelBonus

            let coinsEarned = score / 10
            UserDefaultsManager.shared.coins += coinsEarned

            if level.number < 9 {
                UserDefaultsManager.shared.unlockLevel(level.number + 1)
            }
        } else {
            let coinsEarned = score / 20
            if coinsEarned > 0 {
                UserDefaultsManager.shared.coins += coinsEarned
            }
        }

        let currentBest = UserDefaultsManager.shared.getScore(forLevel: level.number)
        if score > currentBest {
            UserDefaultsManager.shared.setScore(score, forLevel: level.number)
        }

        UserDefaultsManager.shared.addLeaderboardEntry(
            playerName: UserDefaultsManager.shared.playerName,
            avatarIndex: UserDefaultsManager.shared.selectedAvatar,
            level: level.number,
            score: score
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            if won {
                self.gameDelegate?.gameDidWin(score: self.score)
            } else {
                self.gameDelegate?.gameDidLose(score: self.score)
            }
        }
    }

    private var lastUpdateTime: TimeInterval = 0

    override func update(_ currentTime: TimeInterval) {
        let deltaTime = lastUpdateTime == 0 ? 0 : currentTime - lastUpdateTime
        lastUpdateTime = currentTime

        guard !isGameOver, isShooting, let egg = currentEgg else { return }

        let moveX = eggVelocity.dx * CGFloat(deltaTime)
        let moveY = eggVelocity.dy * CGFloat(deltaTime)

        let moveDistance = hypot(moveX, moveY)
        let steps = max(1, Int(moveDistance / (eggSize * 0.3)))
        let stepX = moveX / CGFloat(steps)
        let stepY = moveY / CGFloat(steps)

        for _ in 0..<steps {
            let newX = egg.position.x + stepX
            let newY = egg.position.y + stepY

            if newX <= eggSize / 2 {
                egg.position.x = eggSize / 2
                eggVelocity.dx = -eggVelocity.dx
            } else if newX >= size.width - eggSize / 2 {
                egg.position.x = size.width - eggSize / 2
                eggVelocity.dx = -eggVelocity.dx
            } else {
                egg.position.x = newX
            }

            egg.position.y = newY

            for gridEgg in allEggs {
                let distance = hypot(egg.position.x - gridEgg.position.x, egg.position.y - gridEgg.position.y)
                if distance < eggSize * 0.95 {
                    eggVelocity = .zero
                    snapEggToGrid(egg)
                    return
                }
            }

            if egg.position.y > gridStartY + eggSize / 2 {
                eggVelocity = .zero
                snapEggToGrid(egg)
                return
            }
        }

        if egg.position.y < 0 {
            eggVelocity = .zero
            egg.removeFromParent()
            currentEgg = nil
            updateShotsCounter()
            setupNextShot()
        }
    }
}

extension GameScene: SKPhysicsContactDelegate {
    func didBegin(_ contact: SKPhysicsContact) {
        guard isShooting else { return }

        let bodyA = contact.bodyA
        let bodyB = contact.bodyB

        if (bodyA.categoryBitMask == PhysicsCategory.shootingEgg && bodyB.categoryBitMask == PhysicsCategory.gridEgg) ||
           (bodyB.categoryBitMask == PhysicsCategory.shootingEgg && bodyA.categoryBitMask == PhysicsCategory.gridEgg) {

            if let shootingEgg = currentEgg {
                snapEggToGrid(shootingEgg)
            }
        }
    }
}

struct PhysicsCategory {
    static let none: UInt32 = 0
    static let shootingEgg: UInt32 = 0b1
    static let gridEgg: UInt32 = 0b10
    static let wall: UInt32 = 0b100
}

class EggNode: SKSpriteNode {
    let eggType: EggType
    var gridRow: Int = -1
    var gridCol: Int = -1

    init(type: EggType, size: CGSize) {
        self.eggType = type

        let texture = SKTexture(imageNamed: type.imageName)
        super.init(texture: texture, color: .clear, size: size)

        name = "egg_\(type.rawValue)"
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
