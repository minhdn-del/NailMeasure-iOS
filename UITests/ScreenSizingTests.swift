import XCTest

final class ScreenSizingTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func tap(_ name: String) {
        let item = app.buttons[name].firstMatch
        if name == "saveSession" || name == "exitSizing" {
            for _ in 0..<3 {
                if item.exists && item.isHittable { break }
                app.swipeUp()
            }
        }
        XCTAssertTrue(item.waitForExistence(timeout: 12), name)
        if !item.isHittable { app.swipeUp() }
        item.tap()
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
        let start = edge.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.15, thenDragTo: start.withOffset(CGVector(dx: 60, dy: 0)))
        XCTAssertFalse(shows("11,1"))
        XCTAssertTrue(app.buttons["resetGuide"].waitForExistence(timeout: 3))
        capture("adjusted")
        for _ in 1...4 { tap("confirmWidth") }
        XCTAssertTrue(app.buttons["finishArch"].waitForExistence(timeout: 10))
        capture("arch")
        tap("finishArch")
        XCTAssertTrue(app.buttons["finger0"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["closeSizing"].waitForExistence(timeout: 8))
        let littleFinger = app.buttons["finger4"]
        XCTAssertTrue(littleFinger.isHittable)
        XCTAssertLessThan(littleFinger.frame.maxY, app.buttons["saveSession"].frame.minY)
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
        tap("redo0")
        tap("addWidth")
        tap("confirmWidth")
        tap("saveSession")
        XCTAssertTrue(app.buttons["saveSession"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["saveSession"].isEnabled)
        tap("exitSizing")
        XCTAssertTrue(app.buttons["startBoth"].waitForExistence(timeout: 10))
        app.terminate()
        app.launch()
        tap("history")
        XCTAssertTrue(app.buttons["openRecord"].firstMatch.waitForExistence(timeout:10))
        capture("journal")
        tap("openRecord")
        tap("finger0")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "14,3")).firstMatch.waitForExistence(timeout: 8))
    }

    func testPersonalFit() {
        app.launchArguments = ["-screen.ai.enabled", "YES", "-screen.ai.remember", "NO"]
        app.launch()
        tap("left")
        let status = app.buttons["fitStatus"]
        let confirm = app.buttons["confirmWidth"]
        XCTAssertTrue(status.waitForExistence(timeout: 10))
        XCTAssertTrue(status.label.contains("học"))
        for _ in 1...4 { tap("addWidth") }
        XCTAssertTrue(shows("14,4"))
        capture("learn")
        tap("confirmWidth")
        // One confirmed thumb already opens the caliper for the index finger.
        XCTAssertTrue(status.label.contains("AI gợi ý"))
        XCTAssertTrue(shows("11,2"))
        capture("prediction")
        tap("addWidth")
        XCTAssertTrue(status.label.contains("Đã chỉnh"))
        tap("resetGuide")
        XCTAssertTrue(status.label.contains("AI gợi ý"))
        XCTAssertTrue(shows("11,2"))
        // Resting a fingertip moves the lines, never the suggested opening.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.52, dy: 0.86)).press(forDuration: 0.8)
        XCTAssertTrue(shows("11,2"))
        for _ in 1...2 { tap("addWidth") }
        XCTAssertTrue(shows("11,4"))
        tap("confirmWidth")
        XCTAssertTrue(status.label.contains("AI gợi ý"))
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
        app.launch()
        tap("startBoth")
        let confirm = app.buttons["confirmWidth"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 10))
        XCTAssertLessThan(confirm.frame.maxY, app.frame.height * 0.55)
        let direction = app.staticTexts["entryDirection"]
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
        XCTAssertTrue(direction.label.contains("dưới"))
        tap("turnThumb")
        XCTAssertTrue(direction.label.contains("phải"))
        capture("thumb-right")
        tap("turnThumb")
        for _ in 0..<5 { tap("confirmWidth") }
        tap("finishArch")
        XCTAssertTrue(app.buttons["saveSession"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["saveSession"].isHittable)
    }

    func testStudioSelection() {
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
        app.launchArguments = ["--optics-fixture", "-screen.useEyes", "YES"]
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
        tap("finishArch")
        tap("finger0")
        tap("profile0")
        XCTAssertTrue(app.buttons["loadProfileFixture"].waitForExistence(timeout: 10))
        capture("profile-start")
        capture("photo")
        tap("loadProfileFixture")
        tap("markProfile")
        let frame = app.descendants(matching: .any)["profileImage"].firstMatch
        XCTAssertTrue(frame.waitForExistence(timeout: 10))
        for point in [CGVector(dx: 0.16,dy: 0.58), CGVector(dx: 0.84,dy: 0.58), CGVector(dx: 0.5,dy: 0.44)] {
            frame.coordinate(withNormalizedOffset: point).tap()
        }
        XCTAssertTrue(app.buttons["applyProfile"].waitForExistence(timeout: 10))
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
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Theo cách cũ")).firstMatch.exists)
        capture("comparison")
        tap("saveSession")
        XCTAssertFalse(app.buttons["saveSession"].isEnabled)
        tap("exitSizing")
        tap("history")
        tap("openRecord")
        tap("finger0")
        XCTAssertTrue(app.staticTexts["difference0"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Vòm từ ảnh")).firstMatch.exists)
    }

    func testCalibrationAndTrial() {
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
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Dao động")).firstMatch.waitForExistence(timeout: 8))
        capture("trial")
    }
}
