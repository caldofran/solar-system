import XCTest

@MainActor
final class LessonVisitTests: XCTestCase {
    let app = XCUIApplication()
    let device = XCUIDevice.shared

    override func setUp() async throws {
        continueAfterFailure = false
        device.orientation = UIDevice.current.userInterfaceIdiom == .pad ? .landscapeLeft : .portrait
        app.launchArguments = ["-WhymuUITest"]
        app.launchEnvironment["WHYMU_UI_TEST_OFFLINE"] = "1"
        app.launch()
        tap("museum.orbita")
        tap("missions")
    }

    override func tearDown() async throws { device.orientation = .portrait }

    private func tap(_ id: String) {
        let button = app.buttons[id].firstMatch
        if !button.exists { XCTAssertTrue(button.waitForExistence(timeout: 10), id) }
        if !button.isHittable { button.scrollToVisibleIfNeeded(in: app) }
        if !button.isEnabled { XCTAssertTrue(button.wait(for: \.isEnabled, toEqual: true, timeout: 4), id) }
        button.tap()
    }

    private func capture(_ name: String) {
        RunLoop.current.run(until: Date().addingTimeInterval(0.45))
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    func testDayAndNight() {
        tap("open.solar.light.home")
        XCTAssertTrue(app.buttons["lesson.reset"].waitForExistence(timeout: 8))
        capture("Earth-explore")
        let globe = app.descendants(matching: .any)["lesson.home.globe"].firstMatch
        let start = globe.coordinate(withNormalizedOffset: .init(dx: 0.62, dy: 0.355))
        start.press(forDuration: 0.1, thenDragTo: globe.coordinate(withNormalizedOffset: .init(dx: 0.80, dy: 0.355)))
        XCTAssertTrue(app.buttons["lesson.stop.1"].isSelected)
        capture("Earth-sunset")
        tap("lesson.next")
        XCTAssertTrue(app.buttons["lesson.challenge"].waitForExistence(timeout: 4))
        capture("Earth-midnight")
        tap("lesson.previous")
        tap("lesson.reset")
        tap("lesson.demo")
        tap("lesson.challenge")
        XCTAssertTrue(app.buttons["lesson.check"].waitForExistence(timeout: 4))
        capture("Earth-challenge")
        tap("lesson.option.night")
        tap("lesson.check")
        capture("Earth-retry")
        tap("lesson.hint")
        capture("Earth-hint")
        tap("lesson.explore")
        tap("lesson.challenge")
        XCTAssertTrue(app.buttons["lesson.option.night"].isSelected)
        tap("lesson.next")
        tap("lesson.check")
        XCTAssertFalse(app.buttons["lesson.save"].exists)
        tap("lesson.language")
        device.orientation = .portrait
        tap("lesson.option.day")
        tap("lesson.check")
        finish("Earth")
    }

    func testMoonViews() {
        tap("open.solar.moon.views")
        tap("lesson.option.half")
        tap("lesson.option.whole")
        capture("Moon-prediction")
        if UIDevice.current.userInterfaceIdiom == .pad {
            let orbit = app.descendants(matching: .any)["lesson.moon.views"].firstMatch
            let start = orbit.coordinate(withNormalizedOffset: .init(dx: 0.335, dy: 0.84))
            start.press(forDuration: 0.15, thenDragTo: orbit.coordinate(withNormalizedOffset: .init(dx: 0.51, dy: 0.53)))
            XCTAssertTrue(app.buttons["lesson.stop.2"].isSelected)
        } else {
            tap("lesson.demo")
        }
        capture("Moon-full")
        tap("lesson.next")
        tap("lesson.next")
        tap("lesson.next")
        tap("lesson.challenge")
        let views = app.descendants(matching: .any)["lesson.moon.views"].firstMatch
        XCTAssertTrue((views.value as? String)?.contains("Tapada") == true)
        XCTAssertFalse(app.staticTexts["Luna llena"].exists)
        capture("Moon-challenge")
        tap("lesson.check")
        capture("Moon-retry")
        tap("lesson.stop.0")
        XCTAssertTrue((views.value as? String)?.contains("Tapada") == true)
        tap("lesson.check")
        tap("lesson.hint")
        capture("Moon-hint")
        tap("lesson.stop.3")
        tap("lesson.explore")
        tap("lesson.language")
        tap("lesson.challenge")
        XCTAssertTrue(app.buttons["lesson.stop.3"].isSelected)
        XCTAssertTrue((views.value as? String)?.contains("Covered") == true)
        XCTAssertFalse(app.staticTexts["Third quarter"].exists)
        device.orientation = .portrait
        tap("lesson.check")
        finish("Moon")
    }

    func testOtherQuarterAfterSkippingPrediction() {
        tap("open.solar.moon.views")
        tap("lesson.skip")
        tap("lesson.challenge")
        tap("lesson.previous")
        tap("lesson.check")
        XCTAssertTrue(app.buttons["lesson.save"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Mi predicción"].exists)
    }

    func testSaturnCrossingAndLowerView() {
        tap("open.solar.rings.view")
        let scene = app.descendants(matching: .any)["lesson.rings.scene"].firstMatch
        XCTAssertTrue(scene.waitForExistence(timeout: 8))
        capture("Saturn-explore")
        let track = app.descendants(matching: .any)["lesson.rings.slider"].firstMatch
        let thumb = track.coordinate(withNormalizedOffset: .init(dx: 23 / track.frame.width, dy: 0.5))
        thumb.press(forDuration: 0.15, thenDragTo: track.coordinate(withNormalizedOffset: .init(dx: 0.93, dy: 0.5)))
        XCTAssertTrue(app.buttons["lesson.stop.1"].isSelected)
        tap("lesson.reset")
        let start = scene.coordinate(withNormalizedOffset: .init(dx: 0.5, dy: 0.17))
        start.press(forDuration: 0.15, thenDragTo: scene.coordinate(withNormalizedOffset: .init(dx: 0.5, dy: 0.91)))
        XCTAssertTrue(app.buttons["lesson.stop.1"].isSelected)
        tap("lesson.option.oval")
        tap("lesson.option.line")
        capture("Saturn-prediction")
        tap("lesson.stop.2")
        capture("Saturn-below")
        tap("lesson.challenge")
        XCTAssertTrue(app.buttons["lesson.stop.1"].isSelected)
        capture("Saturn-challenge")
        tap("lesson.stop.0")
        tap("lesson.check")
        capture("Saturn-retry")
        tap("lesson.hint")
        capture("Saturn-hint")
        tap("lesson.explore")
        XCTAssertTrue(app.buttons["lesson.stop.2"].isSelected)
        tap("lesson.challenge")
        XCTAssertTrue(app.buttons["lesson.stop.0"].isSelected)
        tap("lesson.stop.1")
        tap("lesson.next")
        tap("lesson.check")
        XCTAssertFalse(app.buttons["lesson.save"].exists)
        tap("lesson.language")
        device.orientation = .portrait
        tap("lesson.stop.2")
        XCTAssertFalse(app.buttons["lesson.save"].exists)
        tap("lesson.check")
        finish("Saturn")
    }

    func testSaturnWithoutPrediction() {
        tap("open.solar.rings.view")
        tap("lesson.stop.2")
        tap("lesson.skip")
        tap("lesson.challenge")
        tap("lesson.stop.2")
        tap("lesson.check")
        XCTAssertTrue(app.buttons["lesson.save"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Mi predicción"].exists)
    }

    private func finish(_ name: String) {
        XCTAssertTrue(app.buttons["lesson.save"].waitForExistence(timeout: 6))
        capture(name + "-finding")
        tap("lesson.save")
        XCTAssertTrue(app.buttons["lesson.saved"].waitForExistence(timeout: 5))
        capture(name + "-saved")
        tap("lesson.show")
        XCTAssertTrue(app.buttons["lesson.return"].waitForExistence(timeout: 5))
        tap("lesson.compare")
        if name == "Saturn" {
            tap("lesson.above")
            tap("lesson.above")
        }
        if name == "Moon" {
            tap("lesson.cover")
            XCTAssertEqual(app.buttons["lesson.compare"].label, "Switch position")
            XCTAssertEqual(app.buttons["lesson.other"].label, "Try the other side")
            tap("lesson.other")
            tap("lesson.cover")
        }
        capture(name + "-show")
        tap("lesson.return")
        tap("lesson.replay")
        XCTAssertTrue(app.buttons["lesson.reset"].waitForExistence(timeout: 6))
        tap("lesson.back")
        XCTAssertTrue(app.buttons["open.solar.light.home"].waitForExistence(timeout: 6))
    }
}

private extension XCUIElement {
    func scrollToVisibleIfNeeded(in app: XCUIApplication) {
        for _ in 0..<8 where !isHittable {
            let below = frame.midY >= app.frame.midY
            let from = app.coordinate(withNormalizedOffset: .init(dx: 0.06, dy: below ? 0.78 : 0.34))
            let to = app.coordinate(withNormalizedOffset: .init(dx: 0.06, dy: below ? 0.48 : 0.64))
            from.press(forDuration: 0.05, thenDragTo: to)
        }
    }
}
