import Flutter
import UIKit
import XCTest

@testable import platform_methods

class RunnerTests: XCTestCase {

  func testIsEmulatorMatchesBuildEnvironment() {
    #if targetEnvironment(simulator)
    XCTAssertTrue(PlatformMethodsApi.isEmulator())
    #else
    XCTAssertFalse(PlatformMethodsApi.isEmulator())
    #endif
  }

  func testOpenStoreListingRejectsMissingOrNonNumericId() {
    for id in [nil, "", "1/../2"] as [String?] {
      let answered = expectation(description: "answered")
      PlatformMethodsApi.openStoreListing(id) { _, code, _, _ in
        XCTAssertEqual(code, "APP_STORE_ID_MISSING")
        answered.fulfill()
      }
      wait(for: [answered], timeout: 5)
    }
  }
}
