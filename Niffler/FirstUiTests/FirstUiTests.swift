//
//  FirstUiTests.swift
//  FirstUiTests
//
//  Created by Иван Сафронов on 18.12.2026.
//

import XCTest

final class FirstUiTests: XCTestCase {

    // MARK: - Properties

    var app: XCUIApplication!

    // MARK: - Setup

    override func setUp() {
        super.setUp()

        launchAppWithoutLogin()
    }

    // MARK: - Authorization Tests

    func test_Authorization() {
        enterCredentials(login: "stage", password: "12345")
        tapLoginButton()
        verifySpendViewAppeared()
    }

    func test_LoginWithInvalidPassword() {
        enterCredentials(login: "stage", password: "123456")
        tapLoginButton()
        verifyInvalidCredentialsError()
    }

    // MARK: - Registration Tests

    func test_CreateNewAccount() {
        tapCreateNewAccountButton()
        verifyRegistrationScreenAppeared()
        fillRegistrationForm(login: "vanya\(Int.random(in: 100000...999999))", password: "12345")
        tapSignUpButton()

        // TODO: Добавить проверку успешной регистрации
    }

    func test_LoginAndPasswordTransferToRegistration() {
        enterCredentials(login: "stage", password: "12345")
        tapCreateNewAccountButton()
        verifyRegistrationScreenAppeared()
        verifyLoginTransferred("stage")
        togglePasswordVisibility()
        verifyPasswordTransferred("12345")
    }

    // MARK: - DSL
    
    private func launchAppWithoutLogin() {
        XCTContext.runActivity(named: "Запуск приложения без авторизации") { _ in
            app = XCUIApplication()
            app.launchArguments = ["RemoveAuthOnStart"]
            app.launch()
        }
    }

    private func enterCredentials(login: String, password: String) {
        XCTContext.runActivity(named: "Ввод логина «\(login)» и пароля «\(password)» для входа") { _ in
            app.textFields["userNameTextField"].tap()
            app.textFields["userNameTextField"].typeText(login)

            app.secureTextFields["passwordTextField"].tap()
            app.secureTextFields["passwordTextField"].typeText(password + "\n")
        }
    }

    private func fillRegistrationForm(login: String, password: String) {
        XCTContext.runActivity(named: "Ввод логина «\(login)» и пароля «\(password)» с подтверждением при регистрации") { _ in
            app.textFields.matching(identifier: "userNameTextField").element(boundBy: 0).tap()
            app.textFields.matching(identifier: "userNameTextField").element(boundBy: 0).typeText(login)

            app.secureTextFields.matching(identifier: "passwordTextField").element(boundBy: 0).tap()
            app.secureTextFields.matching(identifier: "passwordTextField").element(boundBy: 0).typeText(password)

            app.secureTextFields["confirmPasswordTextField"].tap()
            app.secureTextFields["confirmPasswordTextField"].typeText(password + "\n")
        }
    }
    
    private func tapLoginButton() {
        XCTContext.runActivity(named: "Нажатие на кнопку входа") { _ in
            app.buttons["loginButton"].tap()
        }
    }

    private func tapSignUpButton() {
        XCTContext.runActivity(named: "Нажатие на кнопку «Sign Up»") { _ in
            app.buttons["Sign Up"].tap()
        }
    }
    
    private func tapCreateNewAccountButton() {
        XCTContext.runActivity(named: "Нажатие на ссылку «Create new account»") { _ in
            app.staticTexts["Create new account"].tap()
        }
    }
    
    private func togglePasswordVisibility() {
        XCTContext.runActivity(named: "Переключение видимости пароля") { _ in
            app.buttons.matching(identifier: "passwordTextField").element(boundBy: 1).tap()
        }
    }
    
    private func verifySpendViewAppeared(file: StaticString = #filePath, line: UInt = #line) {
        XCTContext.runActivity(named: "Проверка, что на экране расходов отображается не менее 10 трат") { _ in
            XCTAssertTrue(
                app.scrollViews.switches.firstMatch.waitForExistence(timeout: 4),
                "На экране расходов за 4 секунды не появилась ни одна трата.",
                file: file, line: line
            )
            XCTAssertGreaterThanOrEqual(
                app.scrollViews.switches.count, 10,
                "На экране расходов должно быть не менее 10 трат.",
                file: file, line: line
            )
        }
    }

    private func verifyInvalidCredentialsError(file: StaticString = #filePath, line: UInt = #line) {
        XCTContext.runActivity(named: "Проверка сообщения об ошибке входа") { _ in
            XCTAssertTrue(
                app.staticTexts["Нет такого пользователя. Попробуйте другие данные"].waitForExistence(timeout: 4),
                "За 4 секунды не появилось сообщение «Нет такого пользователя. Попробуйте другие данные».",
                file: file, line: line
            )
        }
    }

    private func verifyRegistrationScreenAppeared(file: StaticString = #filePath, line: UInt = #line) {
        XCTContext.runActivity(named: "Проверка появления экрана регистрации") { _ in
            XCTAssertTrue(
                app.staticTexts["Sign Up"].waitForExistence(timeout: 4),
                "За 4 секунды не появился заголовок «Sign Up» на экране регистрации.",
                file: file, line: line
            )
        }
    }

    private func verifyLoginTransferred(_ login: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTContext.runActivity(named: "Проверка переноса логина «\(login)» в форму регистрации") { _ in
            XCTAssertEqual(
                app.textFields.matching(identifier: "userNameTextField").element(boundBy: 0).value as? String, login,
                "Логин в форме регистрации не совпадает с логином, введённым при входе.",
                file: file, line: line
            )
        }
    }

    private func verifyPasswordTransferred(_ password: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTContext.runActivity(named: "Проверка переноса пароля «\(password)» в форму регистрации") { _ in
            XCTAssertEqual(
                app.textFields["passwordTextField"].value as? String, password,
                "Пароль в форме регистрации не совпадает с паролем, введённым при входе.",
                file: file, line: line
            )
        }
    }
}
