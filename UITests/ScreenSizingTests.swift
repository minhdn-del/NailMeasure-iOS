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

    func testMeasureAndReopen() {
        app.launch()
        tap("left")
        let confirm = app.buttons["confirmWidth"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 10))
        let plus = app.buttons["addWidth"]
        tap("addWidth")
        XCTAssertTrue(app.staticTexts["14,2 mm"].exists || app.staticTexts["Độ mở 14,2 mi li mét"].exists)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.48, dy: 0.78)).tap()
        XCTAssertTrue(plus.exists)
        XCTAssertTrue(app.staticTexts["14,2 mm"].exists || app.staticTexts["Độ mở 14,2 mi li mét"].exists)
        tap("confirmWidth")
        XCTAssertFalse(app.buttons["turnThumb"].exists)
        XCTAssertTrue(confirm.label.contains("giữa"))
        capture("ruler")
        let center = app.buttons["centerGuide"]
        XCTAssertFalse(center.isEnabled)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.54, dy: 0.86)).press(forDuration: 0.75)
        XCTAssertTrue(center.isEnabled)
        XCTAssertTrue(app.staticTexts["11,0 mm"].exists || app.staticTexts["Độ mở 11,0 mi li mét"].exists)
        capture("centered")
        let edge = app.descendants(matching: .any)["edgeFirst"].firstMatch
        XCTAssertTrue(edge.waitForExistence(timeout: 3))
        let start = edge.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.15, thenDragTo: start.withOffset(CGVector(dx: 60, dy: 0)))
        XCTAssertFalse(app.staticTexts["11,0 mm"].exists || app.staticTexts["Độ mở 11,0 mi li mét"].exists)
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
        tap("openRecord")
        tap("finger0")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "14,4")).firstMatch.waitForExistence(timeout: 8))
    }

    func testTouchFit() {
        app.launchArguments = ["--contact-fixture", "-screen.ai.enabled", "YES", "-screen.ai.remember", "NO"]
        app.launch()
        tap("left")
        let status = app.buttons["touchFitStatus"]
        let point = app.coordinate(withNormalizedOffset: CGVector(dx: 0.52, dy: 0.86))
        XCTAssertTrue(status.waitForExistence(timeout: 10))
        for i in 1...2 {
            point.press(forDuration: 0.8)
            tap("addWidth")
            XCTAssertTrue(app.buttons["confirmWidth"].label.contains("mẫu \(i)/2"))
            if i == 2 { capture("learn") }
            tap("confirmWidth")
        }
        XCTAssertTrue(status.label.contains("sẵn sàng"))
        point.press(forDuration: 0.8)
        XCTAssertTrue(status.label.contains("AI gợi ý"))
        XCTAssertTrue(app.staticTexts["11,7 mm"].exists || app.staticTexts["Độ mở 11,7 mi li mét"].exists)
        capture("prediction")
        tap("centerGuide")
        XCTAssertTrue(status.label.contains("sẵn sàng"))
        XCTAssertTrue(app.staticTexts["11,5 mm"].exists || app.staticTexts["Độ mở 11,5 mi li mét"].exists)
        point.press(forDuration: 0.8)
        tap("addWidth")
        XCTAssertTrue(status.label.contains("Đã chỉnh"))
        tap("confirmWidth")
        tap("previousFinger")
        XCTAssertTrue(app.staticTexts["11,9 mm"].exists || app.staticTexts["Độ mở 11,9 mi li mét"].exists)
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
        tap("arrow.up")
        XCTAssertTrue(app.buttons["centerGuide"].isEnabled)
        tap("centerGuide")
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
        tap("confirmWidth")
        tap("shiftLeft")
        XCTAssertTrue(app.buttons["centerGuide"].isEnabled)
        tap("centerGuide")
        XCTAssertFalse(app.buttons["centerGuide"].isEnabled)
        for _ in 0..<4 { tap("confirmWidth") }
        tap("finishArch")
        XCTAssertTrue(app.buttons["saveSession"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["saveSession"].isHittable)
    }

    func testCardCameraAndQuickReview() {
        app.launchArguments = ["--live-card-fixture"]
        app.launch()
        tap("startCard")
        tap("captureCard")
        XCTAssertTrue(app.buttons["guideShutter"].waitForExistence(timeout:12))
        XCTAssertTrue(app.buttons["guideShutter"].isHittable)
        capture("live-aim")
        tap("guideAuto")
        tap("alignSample")
        capture("live-ready")
        tap("guideShutter")
        tap("retakeCard")
        tap("cancelGuide")
        XCTAssertTrue(app.buttons["acceptMarks"].waitForExistence(timeout:12))
        tap("retakeCard")
        tap("guideAuto")
        tap("alignSample")
        XCTAssertTrue(app.buttons["acceptMarks"].waitForExistence(timeout:18))
        tap("acceptMarks")
        tap("reviewFinger2")
        tap("clearMarks")
        XCTAssertFalse(app.buttons["acceptMarks"].isEnabled)
        tap("restoreEdges")
        XCTAssertTrue(app.buttons["acceptMarks"].isEnabled)
        capture("quick-check")
        tap("acceptMarks")
        tap("cardResults")
        tap("editCardEdges")
        XCTAssertTrue(app.buttons["reviewFinger3"].waitForExistence(timeout:12))
        tap("reviewFinger3")
        XCTAssertTrue(app.buttons["acceptMarks"].isEnabled)
    }

    func testFourWithCard() {
        app.launchArguments = ["--card-fixture", "-screen.useEyes", "NO"]
        app.launch()
        tap("startCard")
        XCTAssertTrue(app.buttons["captureCard"].waitForExistence(timeout: 12))
        capture("card-start")
        tap("cardFixture")
        let accept = app.buttons["acceptMarks"]
        XCTAssertTrue(accept.waitForExistence(timeout: 12))
        XCTAssertTrue(accept.isEnabled)
        capture("card-corners")
        tap("clearMarks")
        XCTAssertFalse(accept.isEnabled)
        let image = app.descendants(matching: .any)["cardImage"].firstMatch
        XCTAssertTrue(image.waitForExistence(timeout: 8))
        for point in [CGVector(dx:0.1576,dy:0.07),CGVector(dx:0.8424,dy:0.07),
                      CGVector(dx:0.8424,dy:0.39388),CGVector(dx:0.1576,dy:0.39388)] {
            image.coordinate(withNormalizedOffset:point).tap()
        }
        XCTAssertTrue(accept.isEnabled)
        tap("acceptMarks")
        tap("clearMarks")
        XCTAssertFalse(accept.isEnabled)
        image.coordinate(withNormalizedOffset:CGVector(dx:0.1625,dy:0.54)).tap()
        XCTAssertFalse(accept.isEnabled)
        image.coordinate(withNormalizedOffset:CGVector(dx:0.2375,dy:0.54)).tap()
        XCTAssertTrue(accept.isEnabled)
        tap("card-arrow.right")
        tap("acceptMarks")
        XCTAssertTrue(accept.isEnabled)
        XCTAssertTrue(app.buttons["reviewFinger1"].waitForExistence(timeout: 10))
        Thread.sleep(forTimeInterval:0.4) // Wait for the changing confirmation label to finish its crossfade.
        capture("card-edges")
        for _ in 0..<3 { tap("acceptMarks") }
        tap("polish-Đỏ rượu")
        XCTAssertTrue(app.buttons["cardResults"].isHittable)
        capture("card-color")
        tap("cardResults")
        XCTAssertTrue(app.buttons["saveCard"].waitForExistence(timeout:10))
        XCTAssertTrue(app.staticTexts["Chưa đo ngón cái"].exists)
        capture("card-four")
        tap("addCardThumb")
        tap("turnThumb")
        tap("confirmWidth")
        XCTAssertTrue(app.buttons["saveCard"].waitForExistence(timeout:12))
        XCTAssertFalse(app.staticTexts["Chưa đo ngón cái"].exists)
        capture("card-five")
        tap("saveCard")
        XCTAssertFalse(app.buttons["saveCard"].isEnabled)
        tap("closeCard")
        tap("startCard")
        tap("cardHistory")
        tap("openCardRecord")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format:"label CONTAINS %@", "Đỏ rượu")).firstMatch.waitForExistence(timeout:10))
        XCTAssertFalse(app.buttons["saveCard"].exists)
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
        XCTAssertFalse(app.buttons["shiftLeft"].exists)
        for _ in 0..<9 { tap("confirmWidth") }
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Dao động")).firstMatch.waitForExistence(timeout: 8))
        capture("trial")
    }
}
