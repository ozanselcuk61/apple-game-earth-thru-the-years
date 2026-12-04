import SpriteKit

enum DinosaurFactory {
    static func dinosaurTypes(for era: Era) -> [DinosaurType] {
        switch era {
        case .triassic:
            return [.coelophysis, .plateosaurus]
        case .jurassic:
            return [.smallRaptor, .largeSauropod, .stegosaurus]
        case .cretaceous:
            return [.tRex, .triceratops, .pterodactyl]
        }
    }

    static func bossType(for era: Era) -> DinosaurType {
        switch era {
        case .triassic: return .plateosaurus
        case .jurassic: return .stegosaurus
        case .cretaceous: return .tRex
        }
    }

    static func createDinosaur(for era: Era, subLevel: Int) -> Dinosaur {
        let types = dinosaurTypes(for: era)
        let difficultyFactor = CGFloat(subLevel) / 4.0

        // Higher sub-levels introduce tougher dinosaurs
        let availableTypes: [DinosaurType]
        if subLevel <= 2 {
            availableTypes = Array(types.prefix(Swift.max(1, subLevel)))
        } else {
            availableTypes = types
        }

        let selectedType = availableTypes.randomElement() ?? types[0]
        let patrolRange = CGFloat.random(in: 150...(200 + difficultyFactor * 100))
        return Dinosaur(type: selectedType, patrolRange: patrolRange)
    }

    static func createDinosaurs(count: Int,
                                era: Era,
                                subLevel: Int,
                                levelWidth: CGFloat,
                                groundSegments: [ClosedRange<CGFloat>],
                                hasBoss: Bool = false) -> [Dinosaur] {
        var dinosaurs: [Dinosaur] = []
        let playableEnd = hasBoss ? levelWidth - 700 : levelWidth - 250
        let playableStart: CGFloat = 450
        let span = Swift.max(400, playableEnd - playableStart)
        let spacing = span / CGFloat(Swift.max(1, count))

        for i in 0..<count {
            let dino = createDinosaur(for: era, subLevel: subLevel)
            let baseX = playableStart + spacing * (CGFloat(i) + 0.5)
            let xOffset = CGFloat.random(in: -40...40)
            let rawX = (baseX + xOffset).clamped(to: playableStart...playableEnd)

            if dino.type.isFlying {
                let flyY = Constants.groundHeight + CGFloat.random(in: 120...180)
                dino.position = CGPoint(x: rawX, y: flyY)
                dino.setFlyBaseY(flyY)
                let patrolHalf = CGFloat.random(in: 110...180)
                dino.setPatrolBounds(minX: Swift.max(250, rawX - patrolHalf),
                                     maxX: Swift.min(levelWidth - 250, rawX + patrolHalf))
            } else {
                // Place ground dinosaurs strictly on solid ground segments so they don't walk into death pits
                let segment = nearestSegment(to: rawX, in: groundSegments)
                let margin: CGFloat = Swift.max(40, dino.effectiveBodySize.width / 2 + 10)
                let safeMin = segment.lowerBound + margin
                let safeMax = segment.upperBound - margin

                if safeMax > safeMin {
                    let clampedX = rawX.clamped(to: safeMin...safeMax)
                    dino.position = CGPoint(x: clampedX, y: Constants.groundHeight + 4)
                    let patrolHalf = CGFloat.random(in: 80...150)
                    let minX = Swift.max(safeMin, clampedX - patrolHalf)
                    let maxX = Swift.min(safeMax, clampedX + patrolHalf)
                    dino.setPatrolBounds(minX: minX, maxX: maxX)
                } else {
                    let midX = (segment.lowerBound + segment.upperBound) / 2
                    dino.position = CGPoint(x: midX, y: Constants.groundHeight + 4)
                    dino.setPatrolBounds(minX: midX - 20, maxX: midX + 20)
                }
            }

            dinosaurs.append(dino)
        }

        if hasBoss {
            let boss = Dinosaur(type: bossType(for: era), patrolRange: 260, isBoss: true)
            let bossX = levelWidth - 420
            let segment = nearestSegment(to: bossX, in: groundSegments)
            let margin: CGFloat = boss.effectiveBodySize.width / 2 + 15
            let safeMin = Swift.min(bossX, segment.lowerBound + margin)
            let safeMax = Swift.max(bossX, segment.upperBound - margin)
            boss.position = CGPoint(x: bossX.clamped(to: safeMin...safeMax), y: Constants.groundHeight + 4)
            boss.setPatrolBounds(minX: Swift.max(safeMin, bossX - 180), maxX: Swift.min(safeMax, bossX + 120))
            dinosaurs.append(boss)
        }

        return dinosaurs
    }

    private static func nearestSegment(to x: CGFloat, in segments: [ClosedRange<CGFloat>]) -> ClosedRange<CGFloat> {
        if let containing = segments.first(where: { $0.contains(x) }) {
            return containing
        }
        return segments.min(by: {
            let distA = Swift.min(abs($0.lowerBound - x), abs($0.upperBound - x))
            let distB = Swift.min(abs($1.lowerBound - x), abs($1.upperBound - x))
            return distA < distB
        }) ?? 0...1000
    }
}
