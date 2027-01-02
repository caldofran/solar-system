import XCTest

@MainActor
final class LessonRecoveryTests: XCTestCase {
    private let app = XCUIApplication()
    private let lesson = "solar.light.home"

    override func setUp() async throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = UIDevice.current.userInterfaceIdiom == .pad ? .landscapeLeft : .portrait
        app.launchArguments = ["-WhymuUITest"]
        // A unique disk store survives process death, without using any family data.
        app.launchEnvironment["WHYMU_UI_TEST_STORE"] = UUID().uuidString
        app.launchEnvironment["WHYMU_UI_TEST_OFFLINE"] = "1"
    }

    override func tearDown() async throws {
        XCUIDevice.shared.orientation = .portrait
    }

    func testInterruptedAnswerAndSavedFindingStayWithTheirOwner() {
        app.launch()
        addExplorer("Sol7", english: false)
        openLesson()
        tap("lesson.demo")
        tap("lesson.challenge")
        tap("lesson.next")
        tap("lesson.option.night")
        tap("lesson.check")
        tap("lesson.hint")
        tap("lesson.language")
        let night = app.buttons["lesson.option.night"]
        XCTAssertTrue(night.wait(for: \.label, toEqual: "Night sky", timeout: 8))
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: 8))
        app.activate()
        XCTAssertTrue(night.wait(for: \.isSelected, toEqual: true, timeout: 8))
        relaunch()
        openLesson()
        XCTAssertTrue(app.buttons["lesson.profile"].wait(for: \.label, toEqual: "Explorer, Sol7", timeout: 8))
        XCTAssertTrue(night.isSelected)
        XCTAssertTrue(app.buttons["lesson.stop.0"].isSelected)
        XCTAssertTrue(app.staticTexts["Follow both marks. Which one faces the Sun?"].firstMatch.exists)
        XCTAssertFalse(app.buttons["lesson.save"].exists)

        tap("lesson.option.day")
        tap("lesson.check")
        tap("lesson.save")
        XCTAssertTrue(app.buttons["lesson.saved"].waitForExistence(timeout: 8))
        tap("lesson.replay")
        tap("lesson.next")
        XCTAssertTrue(app.buttons["lesson.stop.1"].wait(for: \.isSelected, toEqual: true, timeout: 8))
        relaunch()

        addExplorer("Rio7", english: true)
        tap("museum.passport")
        XCTAssertTrue(app.staticTexts["passport.count"].wait(for: \.label, toEqual: "0 discoveries", timeout: 8))
        XCTAssertFalse(app.buttons["passport.\(lesson)"].exists)
        tap("passport.close")
        openLesson()
        XCTAssertTrue(app.buttons["lesson.stop.0"].wait(for: \.isSelected, toEqual: true, timeout: 8))
        XCTAssertFalse(app.buttons["lesson.challenge"].exists)
        tap("lesson.back")
        tap("Done")
        tap("museum.return")
        tap("profiles")
        let owner = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Sol7")).firstMatch
        XCTAssertTrue(owner.waitForExistence(timeout: 8))
        owner.tap()
        tap("Done")
        tap("museum.passport")
        XCTAssertTrue(app.staticTexts["passport.count"].wait(for: \.label, toEqual: "1 discovery", timeout: 8))
        tap("passport.\(lesson)")
        XCTAssertTrue(app.buttons["lesson.saved"].waitForExistence(timeout: 8))
        tap("lesson.replay")
        XCTAssertTrue(app.buttons["lesson.stop.1"].wait(for: \.isSelected, toEqual: true, timeout: 8))
    }

    func testLargeTextExposesBothPositionsAndAlternativeControls() {
        app.launchArguments += ["-LessonReduceMotion", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityM"]
        app.launch()
        tap("museum.orbita")
        tap("Controles")
        tap("Misiones")
        tap("open.\(lesson)")
        let globe = app.descendants(matching: .any)["lesson.home.globe"].firstMatch
        XCTAssertTrue(globe.waitForExistence(timeout: 8))
        XCTAssertEqual(globe.value as? String, "Casa, mediodía. Faro, medianoche.")
        capture("Day and night - large text")
        tap("lesson.next")
        tap("lesson.next")
        XCTAssertEqual(globe.value as? String, "Casa, medianoche. Faro, mediodía.")
        tap("lesson.challenge")
        XCTAssertTrue(app.buttons["lesson.check"].waitForExistence(timeout: 8))
        XCTAssertTrue((globe.value as? String)?.contains("tapadas") == true)
        tap("lesson.language")
        XCTAssertTrue((globe.value as? String)?.contains("Covered") == true)
        tap("lesson.next")
        tap("lesson.option.day")
        tap("lesson.check")
        XCTAssertTrue(app.buttons["lesson.save"].waitForExistence(timeout: 8))
        capture("Finding - large text")
    }

    func testReducedMotionMoonAndSaturnRestoreAfterRelaunch() {
        app.launchArguments += ["-LessonReduceMotion"]
        app.launch()
        tap("language")
        tap("museum.orbita")
        tap("missions")
        tap("open.solar.moon.views")
        tap("lesson.option.half")
        tap("lesson.next")
        tap("lesson.challenge")
        tap("lesson.stop.1")
        tap("lesson.hint")
        tap("lesson.back")
        tap("open.solar.rings.view")
        tap("lesson.demo")
        tap("lesson.option.oval")
        tap("lesson.demo")
        tap("lesson.challenge")
        tap("lesson.stop.2")
        tap("lesson.check")
        tap("lesson.save")
        XCTAssertTrue(app.buttons["lesson.saved"].waitForExistence(timeout: 8))
        relaunch()

        tap("museum.passport")
        tap("passport.solar.rings.view")
        XCTAssertTrue(app.staticTexts["Oval"].firstMatch.waitForExistence(timeout: 8))
        tap("lesson.show")
        XCTAssertTrue(app.buttons["lesson.return"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["lesson.profile"].waitForNonExistence(timeout: 5))
        tap("lesson.compare")
        tap("lesson.return")
        tap("lesson.back")
        tap("passport.close")
        tap("museum.orbita")
        tap("missions")
        tap("open.solar.moon.views")
        XCTAssertTrue(app.buttons["lesson.stop.1"].wait(for: \.isSelected, toEqual: true, timeout: 8))
        let moon = app.descendants(matching: .any)["lesson.moon.views"].firstMatch
        XCTAssertTrue((moon.value as? String)?.contains("Covered") == true)
        tap("lesson.check")
        tap("lesson.save")
        XCTAssertTrue(app.buttons["lesson.saved"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["Half the ball"].firstMatch.exists)
    }

    func testModelsLeaveThePausedMapAndItsSelectionIntact() {
        app.launch()
        tap("museum.orbita")
        tap("objects")
        tap("object.Earth")
        XCTAssertTrue(app.buttons["card.close"].waitForExistence(timeout: 8))
        tap("clock.pause")
        let play = app.buttons["clock.pause"]
        XCTAssertTrue(play.wait(for: \.label, toEqual: "Reproducir", timeout: 8))
        let date = app.buttons["clock.date"].label
        let earth = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Tierra")).firstMatch
        let title = earth.label
        XCTAssertFalse(date.isEmpty)
        XCTAssertTrue(title.contains("Tierra"))
        tap("missions")
        for activity in [lesson, "solar.moon.views", "solar.rings.view"] {
            tap("open.\(activity)")
            tap("lesson.demo")
            tap("lesson.back")
        }
        tap("Listo")
        XCTAssertTrue(play.wait(for: \.label, toEqual: "Reproducir", timeout: 8))
        XCTAssertEqual(app.buttons["clock.date"].label, date)
        XCTAssertEqual(earth.label, title)
    }

    func testLessonStepKeys() {
        app.launch()
        tap("museum.orbita")
        tap("missions")
        for (activity, start, steps) in [(lesson, 0, 1), ("solar.moon.views", 1, 1), ("solar.rings.view", 0, 5)] {
            tap("open.\(activity)")
            let initial = app.buttons["lesson.stop.\(start)"]
            XCTAssertTrue(initial.wait(for: \.isSelected, toEqual: true, timeout: 8))
            for _ in 0..<steps { app.typeKey(XCUIKeyboardKey.rightArrow.rawValue, modifierFlags: []) }
            XCTAssertTrue(app.buttons["lesson.stop.\(start + 1)"].wait(for: \.isSelected, toEqual: true, timeout: 4))
            for _ in 0..<steps { app.typeKey(XCUIKeyboardKey.leftArrow.rawValue, modifierFlags: []) }
            XCTAssertTrue(initial.wait(for: \.isSelected, toEqual: true, timeout: 4))
            tap("lesson.back")
        }
    }

    private func relaunch() {
        app.terminate()
        app.launch()
    }

    private func openLesson() {
        tap("museum.orbita")
        tap("missions")
        tap("open.\(lesson)")
    }

    private func addExplorer(_ name: String, english: Bool) {
        tap("profiles")
        tap(english ? "Add explorer" : "Añadir explorador")
        let field = app.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 8))
        field.tap()
        field.typeText(name + "\n")
        XCTAssertTrue(app.staticTexts[name].firstMatch.waitForExistence(timeout: 8))
        tap(english ? "Done" : "Listo")
    }

    private func tap(_ id: String) {
        let button = app.buttons[id].firstMatch
        XCTAssertTrue(button.exists || button.waitForExistence(timeout: 12), "Missing \(id)")
        if !button.isHittable {
            // Start at the edge of the viewport, away from the draggable globe.
            let scroll = app.scrollViews.firstMatch
            for _ in 0..<12 where scroll.exists && !button.isHittable {
                let direction: CGFloat = button.frame.midY < scroll.frame.midY ? -1 : 1
                let start = scroll.coordinate(withNormalizedOffset: .init(dx: 0.04, dy: 0.5 + 0.21 * direction))
                let end = scroll.coordinate(withNormalizedOffset: .init(dx: 0.04, dy: 0.5 - 0.21 * direction))
                start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.15)
            }
        }
        XCTAssertTrue(button.isHittable, "Inaccessible \(id)")
        if id.hasPrefix("lesson.") {
            XCTAssertGreaterThanOrEqual(button.frame.height, 44, id)
            XCTAssertGreaterThanOrEqual(button.frame.width, 44, id)
        }
        button.tap()
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
