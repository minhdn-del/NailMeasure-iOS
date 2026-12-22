import XCTest

final class ScreenSizingTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launch()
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
        tap("left")
        let confirm = app.buttons["confirmWidth"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 10))
        let plus = app.buttons["addWidth"]
        tap("addWidth")
        XCTAssertTrue(app.staticTexts["14,2 mm"].exists || app.staticTexts["Độ mở 14,2 mi li mét"].exists)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.48, dy: 0.24)).tap()
        XCTAssertTrue(plus.exists)
        XCTAssertTrue(app.staticTexts["14,2 mm"].exists || app.staticTexts["Độ mở 14,2 mi li mét"].exists)
        tap("confirmWidth")
        capture("ruler")
        for _ in 1...4 { tap("confirmWidth") }
        XCTAssertTrue(app.buttons["finishArch"].waitForExistence(timeout: 10))
        capture("arch")
        tap("finishArch")
        XCTAssertTrue(app.buttons["redo0"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["closeSizing"].waitForExistence(timeout: 8))
        capture("results")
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
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "14,4")).firstMatch.waitForExistence(timeout: 8))
    }

    func testCalibrationAndTrial() {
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
