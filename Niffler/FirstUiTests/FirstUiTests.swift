//
//  FirstUiTests.swift
//  FirstUiTests
//
//  Created by Иван Сафронов on 18.12.2026.
//

import XCTest

final class FirstUiTests: XCTestCase {

    func testAuthorization() throws {
        let app = XCUIApplication()
        app.launch()
        
        app.textFields["userNameTextField"].tap()
        app.textFields["userNameTextField"].typeText("stage")
        
        app.secureTextFields["passwordTextField"].tap()
        app.secureTextFields["passwordTextField"].typeText("12345")
        
        app.buttons["loginButton"].tap()
        
        let _ = app.scrollViews.switches.element.waitForExistence(timeout: 4)
        
        XCTAssertGreaterThanOrEqual(app.scrollViews.switches.count, 10)
    }
    
    
    func testCreateNewAccount() {
        let app = XCUIApplication()
        app.launch()

        app.staticTexts["Create new account"].tap()

        XCTAssertTrue(app.staticTexts["Sign Up"].waitForExistence(timeout: 4))

        app.textFields.matching(identifier: "userNameTextField").element(boundBy: 0).tap()
        app.textFields.matching(identifier: "userNameTextField").element(boundBy: 0).typeText("vanya\(Int.random(in: 100000...999999))")

        app.secureTextFields.matching(identifier: "passwordTextField").element(boundBy: 0).tap()
        app.secureTextFields.matching(identifier: "passwordTextField").element(boundBy: 0).typeText("12345")

        app.secureTextFields["confirmPasswordTextField"].tap()
        app.secureTextFields["confirmPasswordTextField"].typeText("12345\n")

        app.buttons["Sign Up"].tap()
    }
    
    func testLoginAndPasswordTransferToRegistration() {
        let app = XCUIApplication()
        app.launch()
        
        app.textFields["userNameTextField"].tap()
        app.textFields["userNameTextField"].typeText("stage")
        
        app.secureTextFields["passwordTextField"].tap()
        app.secureTextFields["passwordTextField"].typeText("12345\n")
        
        app.staticTexts["Create new account"].tap()
        
        app.buttons.matching(identifier: "passwordTextField").element(boundBy: 1).tap()
        
        XCTAssertEqual(app.textFields["passwordTextField"].value as? String, "12345")
    }
    
}
