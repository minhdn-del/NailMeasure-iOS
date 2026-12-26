import XCTest

final class ScreenSizingTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func tap(_ name: String) {
        let item = app.buttons[name].firstMatch
        XCTAssertTrue(item.waitForExistence(timeout: 12), name)
        for _ in 0..<3 where !item.isHittable { app.swipeUp() }
        item.tap()
    }

    // Anything on screen whose spoken text holds these words.
    private func text(_ part: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", part)).firstMatch
    }
    private var stored: XCUIElement { app.descendants(matching: .any)["savedMark"].firstMatch }

    private func settle() {
        _ = XCTWaiter.wait(for: [XCTestExpectation(description: "still")], timeout: 0.9)
    }

    private func capture(_ name: String) {
        let image = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        image.name = "sizer-" + name
        image.lifetime = .keepAlways
        add(image)
    }

    private func shows(_ mm: String) -> Bool {
        app.staticTexts[mm + " mm"].exists || app.staticTexts["Độ mở " + mm + " mi li mét"].exists
    }

    func testMeasureAndReopen() {
        app.launchArguments = ["--fresh"]
        app.launch()
        tap("left")
        let confirm = app.buttons["confirmWidth"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 10))
        let plus = app.buttons["addWidth"]
        for _ in 1...2 { tap("addWidth") }
        XCTAssertTrue(shows("14,2"))
        // A brief touch on the glass is not a resting fingertip.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.48, dy: 0.78)).tap()
        XCTAssertTrue(plus.exists)
        XCTAssertTrue(shows("14,2"))
        tap("confirmWidth")
        XCTAssertFalse(app.buttons["turnThumb"].exists)
        XCTAssertTrue(confirm.label.contains("giữa"))
        XCTAssertTrue(shows("11,1"))
        capture("ruler")
        let hint = app.staticTexts["fitHint"]
        XCTAssertTrue(hint.label.contains("Đặt đệm ngón"))
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.54, dy: 0.86)).press(forDuration: 0.75)
        XCTAssertFalse(hint.label.contains("Đặt đệm ngón"))
        XCTAssertTrue(shows("11,1"))
        capture("centered")
        let edge = app.descendants(matching: .any)["edgeFirst"].firstMatch
        XCTAssertTrue(edge.waitForExistence(timeout: 3))
        // Any place on the left half pulls the left edge, far from its visible pad too.
        let start = edge.coordinate(withNormalizedOffset: CGVector(dx: 0.62, dy: 0.1))
        start.press(forDuration: 0.15, thenDragTo: start.withOffset(CGVector(dx: 60, dy: 0)))
        XCTAssertFalse(shows("11,1"))
        XCTAssertTrue(app.buttons["resetGuide"].waitForExistence(timeout: 3))
        capture("adjusted")
        for _ in 1...4 { tap("confirmWidth") }
        // The last finger leads straight to the numbers, and they are already stored.
        let thumb = app.buttons["finger0"]
        XCTAssertTrue(thumb.waitForExistence(timeout: 10))
        XCTAssertTrue(stored.waitForExistence(timeout: 5))
        let littleFinger = app.buttons["finger4"]
        XCTAssertTrue(littleFinger.isHittable)
        XCTAssertLessThan(littleFinger.frame.maxY, app.buttons["exitSizing"].frame.minY)
        // The curve is asked once, on the same page, and every number follows it.
        XCTAssertTrue(app.staticTexts["archPrompt"].exists)
        capture("arch")
        let usual = thumb.label
        tap("arch-high")
        XCTAssertNotEqual(thumb.label, usual)
        XCTAssertFalse(app.staticTexts["archPrompt"].exists)
        tap("arch-normal")
        XCTAssertEqual(thumb.label, usual)
        capture("results")
        tap("tipChart")
        let meaning = app.staticTexts["codeMeaning"]
        XCTAssertTrue(meaning.waitForExistence(timeout:10))
        XCTAssertTrue(meaning.label.contains("16 mm"))
        capture("tipchart")
        tap("tipCode9")
        XCTAssertTrue(meaning.label.contains("8 mm"))
        tap("closeTipChart")
        tap("finger0")
        XCTAssertTrue(text("Trên kính").waitForExistence(timeout: 5))
        capture("details")
        tap("redo0")
        XCTAssertTrue(app.buttons["confirmWidth"].waitForExistence(timeout: 8))
        XCTAssertTrue(shows("14,2"))
        tap("addWidth")
        tap("confirmWidth")
        XCTAssertTrue(stored.waitForExistence(timeout: 5))
        tap("exitSizing")
        XCTAssertTrue(app.buttons["startBoth"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["resumeDraft"].exists)
        app.terminate()
        app.launchArguments = []
        app.launch()
        tap("history")
        let record = app.buttons["openRecord"].firstMatch
        XCTAssertTrue(record.waitForExistence(timeout: 10))
        capture("journal")
        let card = record.label
        tap("openRecord")
        tap("finger0")
        XCTAssertTrue(text("14,3").waitForExistence(timeout: 8))
        // A stored record follows a new curve without measuring again, and can be deleted.
        let before = app.buttons["finger0"].label
        tap("arch-flat")
        XCTAssertNotEqual(app.buttons["finger0"].label, before)
        tap("arch-normal")
        XCTAssertEqual(app.buttons["finger0"].label, before)
        capture("record")
        tap("deleteRecord")
        tap("Xóa")
        XCTAssertTrue(app.navigationBars["Sổ móng của tôi"].waitForExistence(timeout: 8))
        XCTAssertFalse(app.buttons.matching(NSPredicate(format: "identifier == %@ AND label == %@", "openRecord", card)).firstMatch.exists)
    }

    func testSecondLook() {
        app.launchArguments = ["--fresh", "-screen.ai.enabled", "YES", "-screen.ai.remember", "NO"]
        app.launch()
        tap("left")
        for _ in 1...5 { tap("confirmWidth") }
        // Thumb, middle and little finger lie within 0.1 mm of another code.
        let again = app.buttons["checkFingers"]
        XCTAssertTrue(again.waitForExistence(timeout: 10))
        XCTAssertTrue(again.label.contains("3 ngón"))
        XCTAssertTrue(app.buttons["finger0"].label.contains("nên đo kiểm"))
        XCTAssertFalse(app.buttons["finger1"].label.contains("nên đo kiểm"))
        tap("checkFingers")
        // The lines open away from the first reading and the figure stays hidden.
        let confirm = app.buttons["confirmWidth"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 8))
        XCTAssertFalse(confirm.isEnabled)
        XCTAssertFalse(shows("14,8"))
        XCTAssertTrue(text("Đo kiểm 1 / 3").exists)
        capture("second-look")
        for steps in [8, 7, 8] {
            for _ in 1...steps { tap("reduceWidth") }
            XCTAssertTrue(confirm.isEnabled)
            tap("confirmWidth")
        }
        XCTAssertTrue(app.buttons["finger0"].waitForExistence(timeout: 8))
        XCTAssertFalse(again.exists)
        XCTAssertTrue(app.buttons["finger0"].label.contains("đã đo kiểm"))
        XCTAssertTrue(stored.exists)
        tap("finger0")
        XCTAssertTrue(text("14,0 · 14,0").waitForExistence(timeout: 5))
        capture("settled")
        tap("exitSizing")
    }

    func testPauseAndResume() {
        let ai = ["-screen.ai.enabled", "YES", "-screen.ai.remember", "NO"]
        app.launchArguments = ["--fresh"] + ai
        app.launch()
        tap("right")
        let plus = app.buttons["addWidth"]
        XCTAssertTrue(plus.waitForExistence(timeout: 10))
        // Holding the button keeps stepping.
        plus.press(forDuration: 1.2)
        XCTAssertFalse(shows("14,0") || shows("14,1"))
        tap("confirmWidth")
        tap("Tùy chọn đo")
        tap("Thoát lượt đo")
        let resume = app.buttons["resumeDraft"]
        XCTAssertTrue(resume.waitForExistence(timeout: 10))
        XCTAssertTrue(resume.label.contains("1/5"))
        capture("resume")
        app.terminate()
        app.launchArguments = ai
        app.launch()
        tap("resumeDraft")
        let confirm = app.buttons["confirmWidth"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 10))
        XCTAssertTrue(confirm.label.contains("giữa"))
        XCTAssertTrue(app.buttons["fitStatus"].label.contains("Gợi ý"))
        for _ in 1...4 { tap("confirmWidth") }
        XCTAssertTrue(app.buttons["finger0"].waitForExistence(timeout: 10))
        tap("exitSizing")
        XCTAssertTrue(app.buttons["startBoth"].waitForExistence(timeout: 10))
        XCTAssertFalse(resume.exists)
    }

    func testCombinedOption() {
        app.launchArguments = ["--fresh", "--optics-fixture"]
        app.launch()
        tap("startCombined")
        XCTAssertTrue(app.buttons["confirmWidth"].waitForExistence(timeout: 10))
        for _ in 0..<10 { tap("confirmWidth") }
        // The glass is done, so the arch photos begin by themselves with the first finger.
        XCTAssertTrue(text("Vòm · 1/10").waitForExistence(timeout: 12))
        capture("combined")
        tap("skipProfile")
        XCTAssertTrue(text("Vòm · 2/10").waitForExistence(timeout: 10))
        tap("loadProfilePhoto")
        tap("markProfile")
        let drawn = app.descendants(matching: .any)["profileImage"].firstMatch
        XCTAssertTrue(drawn.waitForExistence(timeout: 10))
        for point in [CGVector(dx: 0.20,dy: 0.62), CGVector(dx: 0.80,dy: 0.62)] {
            drawn.coordinate(withNormalizedOffset: point).tap()
        }
        // Applying one finger leads straight to the next.
        tap("applyProfile")
        XCTAssertTrue(text("Vòm · 3/10").waitForExistence(timeout: 10))
        tap("closeProfile")
        let rest = app.buttons["archRun"]
        XCTAssertTrue(rest.waitForExistence(timeout: 10))
        XCTAssertTrue(rest.label.contains("9 móng"))
        // Measuring one finger again leads back to the numbers, not into the photos a second time.
        tap("finger0")
        tap("redo0")
        tap("confirmWidth")
        XCTAssertTrue(app.buttons["redo0"].waitForExistence(timeout: 10))
        settle()
        settle()
        XCTAssertFalse(app.buttons["skipProfile"].exists)
        XCTAssertFalse(text("Vòm · 1/").exists)
    }

    func testPersonalFit() {
        app.launchArguments = ["--fresh", "-screen.ai.enabled", "YES", "-screen.ai.remember", "NO"]
        app.launch()
        tap("left")
        let status = app.buttons["fitStatus"]
        let confirm = app.buttons["confirmWidth"]
        XCTAssertTrue(status.waitForExistence(timeout: 10))
        XCTAssertTrue(status.label.contains("Tự căn"))
        for _ in 1...4 { tap("addWidth") }
        XCTAssertTrue(shows("14,4"))
        capture("learn")
        tap("confirmWidth")
        // One confirmed thumb already opens the caliper for the index finger.
        XCTAssertTrue(status.label.contains("Gợi ý"))
        XCTAssertTrue(shows("11,2"))
        capture("prediction")
        tap("addWidth")
        XCTAssertTrue(status.label.contains("Đã chỉnh"))
        tap("resetGuide")
        XCTAssertTrue(status.label.contains("Gợi ý"))
        XCTAssertTrue(shows("11,2"))
        // Resting a fingertip moves the lines, never the suggested opening.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.52, dy: 0.86)).press(forDuration: 0.8)
        XCTAssertTrue(shows("11,2"))
        for _ in 1...2 { tap("addWidth") }
        XCTAssertTrue(shows("11,4"))
        tap("confirmWidth")
        XCTAssertTrue(status.label.contains("Gợi ý"))
        XCTAssertTrue(shows("11,8"))
        tap("previousFinger")
        XCTAssertTrue(shows("11,4"))
        XCTAssertTrue(status.label.contains("Đã chỉnh"))
        tap("confirmWidth")
        // An opening far from the other fingers is questioned once and kept on the second tap.
        let wheel = app.descendants(matching: .any)["widthWheel"].firstMatch
        XCTAssertTrue(wheel.waitForExistence(timeout: 3))
        let grip = wheel.coordinate(withNormalizedOffset: CGVector(dx: 0.72, dy: 0.5))
        grip.press(forDuration: 0.15, thenDragTo: grip.withOffset(CGVector(dx: -230, dy: 0)))
        XCTAssertFalse(shows("11,8"))
        tap("confirmWidth")
        XCTAssertTrue(confirm.label.contains("Vẫn ghi"))
        capture("doubt")
        tap("confirmWidth")
        XCTAssertTrue(confirm.label.contains("út"))
    }

    func testHandsStayUpright() {
        app.launchArguments = ["--fresh"]
        app.launch()
        tap("startBoth")
        let confirm = app.buttons["confirmWidth"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 10))
        XCTAssertLessThan(confirm.frame.maxY, app.frame.height * 0.55)
        // One line says where the finger goes and from which side.
        let direction = app.staticTexts["fitHint"]
        XCTAssertTrue(direction.label.contains("dưới"))
        tap("turnThumb")
        XCTAssertTrue(direction.label.contains("trái"))
        let edge = app.descendants(matching: .any)["edgeFirst"].firstMatch
        XCTAssertTrue(edge.waitForExistence(timeout: 3))
        let start = edge.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.15, thenDragTo: start.withOffset(CGVector(dx: 0, dy: 60)))
        XCTAssertFalse(shows("14,0"))
        tap("resetGuide")
        XCTAssertTrue(shows("14,0"))
        XCTAssertFalse(app.buttons["resetGuide"].exists)
        capture("thumb-left")
        tap("confirmWidth")
        XCTAssertFalse(app.buttons["turnThumb"].exists)
        XCTAssertTrue(direction.label.contains("dưới"))
        tap("previousFinger")
        XCTAssertTrue(direction.label.contains("trái"))
        for _ in 0..<5 { tap("confirmWidth") }
        // The right thumb opens the way the left one was measured, from its own side.
        XCTAssertTrue(direction.label.contains("phải"))
        // The picture is measured afterwards, so the lines must have stopped sliding open.
        settle()
        capture("thumb-right")
        tap("turnThumb")
        XCTAssertTrue(direction.label.contains("dưới"))
        for _ in 0..<5 { tap("confirmWidth") }
        // Ten fingers fit one page. Touching one opens its own numbers.
        let last = app.buttons["finger9"]
        XCTAssertTrue(last.waitForExistence(timeout: 10))
        XCTAssertTrue(last.isHittable && app.buttons["finger0"].isHittable)
        XCTAssertLessThan(last.frame.maxY, app.buttons["exitSizing"].frame.minY)
        capture("both")
        tap("finger9")
        XCTAssertTrue(app.buttons["redo9"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["finger0"].exists)
        app.segmentedControls.buttons["Tay trái"].tap()
        XCTAssertTrue(app.buttons["finger0"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["exitSizing"].isHittable)
    }

    func testStudioSelection() {
        app.launchArguments = ["--fresh"]
        app.launch()
        XCTAssertTrue(app.buttons["startBoth"].waitForExistence(timeout: 12))
        XCTAssertFalse(app.buttons["startCard"].exists)
        capture("studio")
        tap("cameraMenu")
        XCTAssertTrue(app.buttons["chooseNail"].waitForExistence(timeout: 12))
        capture("camera-menu")
        tap("chooseNail")
        tap("nail3")
        let current = app.staticTexts["selectedDigit"]
        XCTAssertTrue(current.label.contains("áp út trái"))
        capture("choose-left")
        app.segmentedControls.buttons["Tay phải"].tap()
        tap("nail5")
        XCTAssertTrue(current.label.contains("cái phải"))
        capture("choose-right")
        tap("name4")
        XCTAssertTrue(current.label.contains("út phải"))
        XCTAssertTrue(app.buttons["scanSelected"].label.contains("út phải"))
        tap("cancelPicker")
        tap("closeCameraMenu")
        XCTAssertTrue(app.buttons["startBoth"].waitForExistence(timeout: 10))
    }

    // The first scan opens on its three drawn steps, and only then on the camera. The Simulator
    // has no LiDAR, so the camera's own refusal ends the walk. Every screen on the way must draw.
    func testScanIntro() {
        app.launchArguments = ["--fresh"]
        app.launch()
        tap("cameraMenu")
        tap("chooseNail")
        tap("scanSelected")
        XCTAssertTrue(app.buttons["startScan"].waitForExistence(timeout: 12))
        XCTAssertTrue(text("Giữ yên, máy tự chụp").exists)
        capture("intro")
        tap("startScan")
        XCTAssertTrue(text("Chưa thể quét").waitForExistence(timeout: 15))
        app.buttons["Về menu camera"].firstMatch.tap()
        XCTAssertTrue(app.buttons["chooseNail"].waitForExistence(timeout: 10))
        // The steps are for the first scan only.
        tap("chooseNail")
        tap("scanSelected")
        XCTAssertTrue(text("Chưa thể quét").waitForExistence(timeout: 15))
        XCTAssertFalse(app.buttons["startScan"].exists)
    }

    func testStudioSettings() {
        app.launch()
        tap("settings")
        let feedback = app.switches["studioHaptics"].firstMatch
        XCTAssertTrue(feedback.waitForExistence(timeout: 12))
        let on = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Đã bật rung nhẹ")).firstMatch
        let off = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Đã tắt rung")).firstMatch
        let original = on.exists
        feedback.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        tap("doneSettings")
        tap("settings")
        XCTAssertTrue(feedback.waitForExistence(timeout: 12))
        XCTAssertTrue((original ? off : on).waitForExistence(timeout: 6))
        feedback.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        XCTAssertTrue((original ? on : off).waitForExistence(timeout: 6))
        tap("doneSettings")
    }

    func testPhaseTwo() {
        app.launchArguments = ["--fresh", "--optics-fixture", "-screen.useEyes", "YES", "-trial.enabled", "YES"]
        app.launch()
        tap("settings")
        XCTAssertTrue(app.switches["useEyes"].firstMatch.waitForExistence(timeout: 12))
        capture("optics")
        tap("editPD")
        let pd = app.textFields["pdValue"]
        XCTAssertTrue(pd.waitForExistence(timeout: 8))
        pd.tap()
        pd.typeText("6")
        XCTAssertFalse(app.buttons["savePD"].isEnabled)
        pd.typeText("3")
        tap("savePD")
        tap("editPD")
        tap("clearPD")
        tap("doneSettings")
        tap("right")
        XCTAssertTrue(app.buttons["confirmWidth"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "300 mm")).firstMatch.waitForExistence(timeout: 8))
        capture("eyes")
        for _ in 0..<5 { tap("confirmWidth") }
        tap("finger0")
        tap("profile0")
        XCTAssertTrue(app.buttons["loadProfileFixture"].waitForExistence(timeout: 10))
        capture("profile-start")
        capture("photo")
        // A drawn photo runs the edge follower end to end: two marks, and the line finds the nail.
        tap("loadProfilePhoto")
        tap("markProfile")
        let drawn = app.descendants(matching: .any)["profileImage"].firstMatch
        XCTAssertTrue(drawn.waitForExistence(timeout: 10))
        for point in [CGVector(dx: 0.20,dy: 0.62), CGVector(dx: 0.80,dy: 0.62)] {
            drawn.coordinate(withNormalizedOffset: point).tap()
        }
        XCTAssertTrue(app.buttons["applyProfile"].waitForExistence(timeout: 10))
        XCTAssertTrue(text("Đường xanh phải trùng mép trước").exists)
        // The drawn nail arches 0,19 of its width. The table edge behind it must not change that.
        XCTAssertTrue(text("Vòm 0,19 · gần hình Vừa").exists)
        capture("trace")
        // The third mark is the way out, and the traced edge the way back. With the third mark on
        // the edge, the line still follows the edge.
        tap("profileMode")
        XCTAssertTrue(text("bám mép qua mốc 3").waitForExistence(timeout: 5))
        XCTAssertTrue(text("Vòm 0,19").exists)
        tap("profileMode")
        XCTAssertTrue(text("Đường xanh phải trùng mép trước").waitForExistence(timeout: 5))
        tap("applyProfile")
        tap("profile0")
        // A photo that shows the face of the nail has two edges from mark to mark. It is refused
        // with the reason, and the three marks take over.
        tap("loadProfileFace")
        tap("markProfile")
        let facing = app.descendants(matching: .any)["profileImage"].firstMatch
        XCTAssertTrue(facing.waitForExistence(timeout: 10))
        for point in [CGVector(dx: 0.20,dy: 0.62), CGVector(dx: 0.80,dy: 0.62)] {
            facing.coordinate(withNormalizedOffset: point).tap()
        }
        XCTAssertTrue(text("hai đường mép").waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["applyProfile"].exists)
        // Both ways on are offered as buttons: another photo, or the third mark.
        XCTAssertTrue(app.buttons["retakeProfile"].exists)
        capture("double")
        // The person points at the front edge, the lower line, and the edge through that mark is followed.
        tap("profileMode")
        XCTAssertTrue(text("đường nằm dưới").waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["applyProfile"].exists)
        facing.coordinate(withNormalizedOffset: CGVector(dx: 0.5,dy: 0.554)).tap()
        XCTAssertTrue(app.buttons["applyProfile"].waitForExistence(timeout: 5))
        // The front edge of the drawing arches 0,11. The followed edge and the circle through the
        // three marks both land within a hundredth of that.
        XCTAssertTrue(text("Vòm 0,1").waitForExistence(timeout: 5))
        capture("pinned")
        tap("closeProfile")
        tap("profile0")
        XCTAssertTrue(app.buttons["loadProfileFixture"].waitForExistence(timeout: 10))
        tap("loadProfileFixture")
        tap("markProfile")
        let frame = app.descendants(matching: .any)["profileImage"].firstMatch
        XCTAssertTrue(frame.waitForExistence(timeout: 10))
        for point in [CGVector(dx: 0.16,dy: 0.58), CGVector(dx: 0.84,dy: 0.58), CGVector(dx: 0.5,dy: 0.44)] {
            frame.coordinate(withNormalizedOffset: point).tap()
        }
        XCTAssertTrue(app.buttons["applyProfile"].waitForExistence(timeout: 10))
        // The curve through the three marks is read against the three drawings.
        XCTAssertTrue(text("gần hình Vừa").exists)
        tap("profile-arrow.up")
        capture("points")
        tap("applyProfile")
        tap("reference0")
        let field = app.textFields["referenceMM"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("14")
        tap("recordReference")
        XCTAssertTrue(app.staticTexts["difference0"].waitForExistence(timeout: 10))
        XCTAssertTrue(text("Cách cũ").exists)
        capture("comparison")
        XCTAssertTrue(stored.exists)
        // During a trial the references of a whole hand are typed in one pass, the first one already there.
        // Closing the open finger brings the tiles under the table into view.
        tap("finger0")
        tap("referenceTable")
        let first = app.textFields["referenceRow5"]
        XCTAssertTrue(first.waitForExistence(timeout: 10))
        XCTAssertEqual(first.value as? String, "14,00")
        let second = app.textFields["referenceRow6"]
        second.tap()
        second.typeText("11")
        capture("references")
        tap("recordReferences")
        tap("finger1")
        XCTAssertTrue(app.staticTexts["difference1"].waitForExistence(timeout: 10))
        tap("exitSizing")
        tap("history")
        tap("openRecord")
        tap("finger0")
        XCTAssertTrue(app.staticTexts["difference0"].waitForExistence(timeout: 10))
        XCTAssertTrue(text("Ảnh 0,").exists)
        // The trial kept both photos that were marked: the one applied and the one walked away from.
        app.terminate()
        app.launchArguments = ["--optics-fixture", "-trial.enabled", "YES"]
        app.launch()
        tap("settings")
        XCTAssertTrue(app.switches["useEyes"].firstMatch.waitForExistence(timeout: 12))
        app.swipeUp()
        app.swipeUp()
        XCTAssertTrue(app.buttons["trialClear"].waitForExistence(timeout: 8))
        XCTAssertTrue(text("Xóa 2 ảnh vòm").exists)
        XCTAssertTrue(app.descendants(matching: .any)["trialExport"].firstMatch.exists)
        capture("fieldlog")
        tap("trialClear")
        let wipe = app.buttons["Xóa"].firstMatch
        XCTAssertTrue(wipe.waitForExistence(timeout: 5))
        wipe.tap()
        XCTAssertFalse(app.buttons["trialClear"].waitForExistence(timeout: 2))
        // Clearing a trial never touches a record.
        tap("doneSettings")
        tap("history")
        XCTAssertTrue(app.buttons["openRecord"].firstMatch.waitForExistence(timeout: 8))
    }

    func testCalibrationAndTrial() {
        app.launchArguments = ["--fresh"]
        app.launch()
        tap("settings")
        tap("calibration")
        XCTAssertTrue(app.buttons["applyScale"].waitForExistence(timeout: 8))
        capture("calibration")
        tap("closeRuler")
        tap("trialA")
        XCTAssertTrue(app.buttons["confirmWidth"].waitForExistence(timeout: 10))
        // The first trial keeps the centre fixed, so it offers no edge pads.
        XCTAssertFalse(app.descendants(matching: .any)["edgeFirst"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["widthWheel"].firstMatch.exists)
        for _ in 0..<9 { tap("confirmWidth") }
        XCTAssertTrue(text("Dao động").waitForExistence(timeout: 8))
        XCTAssertTrue(stored.exists)
        capture("trial")
        tap("exitSizing")
        XCTAssertTrue(app.buttons["startBoth"].waitForExistence(timeout: 10))
    }
}
