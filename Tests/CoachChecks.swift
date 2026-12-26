import Foundation

// The coach may be slow to speak and must never flicker. Frames arrive every 0.11 s here.
func coachChecks() {
    var clock = 0.0
    func feed(_ coach: inout ScanCoach, _ hint: ScanHint, cm: Int? = 30, seconds: Double) {
        for _ in 0..<Int((seconds/0.11).rounded()) {
            coach.update(hint,cm:cm,at:clock)
            clock += 0.11
        }
    }

    var coach = ScanCoach()
    check(coach.step == .distance && coach.cue == .raise && !coach.cleared, "the coach opens on the distance")

    // Everything already in place: each step is still shown, in order, with its tick.
    var visited = [CoachStep.distance]
    var ticked = Set<CoachStep>()
    var reached = 0.0
    for _ in 0..<28 {
        coach.update(.still,cm:30,at:clock)
        if visited.last != coach.step {
            visited.append(coach.step)
            reached = clock
        }
        if coach.cleared { ticked.insert(coach.step) }
        clock += 0.11
    }
    check(visited == [.distance,.aim,.hold], "steps open one at a time and in order")
    check(ticked == [.distance,.aim], "a step shows its tick before the next one opens")
    check(reached >= 2*ScanCoach.dwell && reached < 2.5, "two steps take long enough to be seen and no longer")
    check(coach.step == .hold && coach.cue == .steady && !coach.cleared, "a nail in place ends on hold still")
    check(coach.reading(at:clock) && !coach.reading(at:reached+ScanCoach.settle-0.05) && coach.reading(at:reached+ScanCoach.settle+0.05),
          "the nail is read a moment after the last step opens, not sooner")
    check(!ScanCoach().reading(at:clock) && !ScanCoach(step:.aim,cue:.find).reading(at:clock),
          "nothing is read while the phone and the nail are still being placed")

    // Single bad frames, each for a different reason, change nothing on the card.
    coach.update(.glare,cm:30,at:clock)
    clock += 0.11
    coach.update(.moveLeft,cm:30,at:clock)
    clock += 0.11
    coach.update(.closer,cm:50,at:clock)
    clock += 0.11
    check(coach.step == .hold && coach.cue == .steady, "three bad frames in a row leave the card alone")
    feed(&coach,.still,seconds:0.5)

    // Trouble that lasts is named, and stays long enough to be read.
    feed(&coach,.glare,seconds:0.7)
    check(coach.cue == .steady, "glare for half a second is not worth a word")
    feed(&coach,.glare,seconds:0.5)
    check(coach.step == .hold && coach.cue == .glare, "lasting glare is named without leaving the step")
    feed(&coach,.still,seconds:0.6)
    check(coach.cue == .glare, "advice stays long enough to be read")
    feed(&coach,.still,seconds:1.0)
    check(coach.cue == .steady, "advice goes once the trouble has")

    // Troubles that take turns never agree with each other, and still add up.
    for i in 0..<18 {
        coach.update(i%2 == 0 ? .sparse : .flat,cm:30,at:clock)
        clock += 0.11
    }
    check(coach.step == .hold && coach.cue.trouble, "troubles that take turns are still named")

    // Out of range for good goes back to the first step.
    feed(&coach,.closer,cm:50,seconds:0.6)
    check(coach.step == .hold, "half a second out of range is not a step back")
    feed(&coach,.closer,cm:50,seconds:0.6)
    check(coach.step == .distance && coach.cue == .closer, "a second out of range returns to the distance")
    feed(&coach,.moveLeft,seconds:1.6)
    check(coach.step == .aim && coach.cue == .left, "back in range the search opens with its arrow")

    // An arrow follows the hand at once.
    feed(&coach,.moveRight,seconds:0.2)
    check(coach.cue == .left, "two frames do not turn an arrow")
    feed(&coach,.moveRight,seconds:0.45)
    check(coach.cue == .right, "an arrow turns within half a second")

    // No distance reading: stay on the first step for a while, then let the search begin.
    coach = ScanCoach()
    feed(&coach,.seek,cm:nil,seconds:3.5)
    check(coach.step == .distance && coach.cue == .raise && !coach.cleared, "no reading keeps asking for the distance")
    feed(&coach,.seek,cm:nil,seconds:2.0)
    check(coach.step == .aim && coach.cue == .find, "the search begins without a reading after a few seconds")

    // A hand in view is something to aim at, with a reading or without.
    coach = ScanCoach()
    feed(&coach,.moveUp,cm:nil,seconds:1.3)
    check(coach.step == .aim && coach.cue == .up, "a hand in view opens the search")

    // Poor light at the right distance is not a distance problem.
    coach = ScanCoach()
    feed(&coach,.light,cm:30,seconds:1.3)
    check(coach.step == .aim && coach.cue == .find, "poor light at the right distance belongs to the search")
    feed(&coach,.light,cm:30,seconds:1.0)
    check(coach.cue == .dark, "a step opens on its own instruction and names trouble once it has lasted")

    // The same on the last step: it opens on hold still, whatever the first frames complain of.
    coach = ScanCoach()
    feed(&coach,.sparse,cm:nil,seconds:2.1)
    check(coach.step == .hold && coach.cue == .steady, "the last step opens on hold still")
    feed(&coach,.sparse,cm:nil,seconds:1.3)
    check(coach.cue == .noDepth, "and says what is in the way when it stays")

    // Every reason a frame can give has a place on the card.
    let reasons: [ScanHint] = [.moveLeft,.moveRight,.moveUp,.moveDown,.seek,.centerNail,.upright,.showHand,
                               .wrongHand,.wrongFinger,.closer,.farther,.focus,.light,.glare,.still,.depth,
                               .flat,.slow,.model,.calibration,.sparse,.uneven,.unstable,.outline]
    check(reasons.allSatisfy { reason in
        let place = reason.coaching
        // A cue that names no step is trouble, and an arrow belongs to the search.
        return (place.step != nil || place.cue.trouble) && (!place.cue.direction || place.step == .aim)
    }, "every frame reason maps to a step or to named trouble")
    check(ScanHint.closer.coaching.step == .distance && ScanHint.farther.coaching.step == .distance &&
          ScanHint.still.coaching.cue == .steady, "range belongs to the first step and a steady nail to the last")

    // A handful of plain words. Nothing about sensors, depth or samples.
    for cue in CoachCue.allCases {
        for hand in 0...1 {
            let title = cue.title(hand:hand,digit:"ngón áp út trái")
            let words = (title+" "+cue.tip).lowercased()
            check(!title.isEmpty && title.count <= 30 && cue.tip.count <= 34 && cue.trouble == !cue.tip.isEmpty,
                  "short words for \(cue), hand \(hand)")
            check(!words.contains("lidar") && !words.contains("độ sâu") && !words.contains("mẫu"),
                  "plain words for \(cue), hand \(hand)")
        }
    }
    check(CoachStep.allCases.allSatisfy { !$0.name.isEmpty && !$0.passed.isEmpty && $0.opening.coachingStep == $0 },
          "each step has a name, a tick and an opening cue of its own")
    check(CoachStep.allCases.allSatisfy { $0.name != $0.opening.title(hand:0,digit:"") },
          "the rail names the step and the card says what to do, in different words")
    check(CoachStep.distance.field > CoachStep.aim.field && CoachStep.aim.field > CoachStep.hold.field &&
          CoachStep.hold.field == NailScan.previewFraction, "the picture closes in at each step")
}

private extension CoachCue {
    // The step whose own instruction this is. Trouble belongs to no single step.
    var coachingStep: CoachStep? {
        switch self {
        case .raise, .farther, .closer: return .distance
        case .find, .left, .right, .up, .down, .oneNail, .otherHand, .otherFinger, .pointUp: return .aim
        case .steady: return .hold
        default: return nil
        }
    }
}
