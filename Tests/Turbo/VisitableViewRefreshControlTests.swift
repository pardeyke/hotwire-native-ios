@testable import HotwireNative
import WebKit
import XCTest

@MainActor
final class VisitableViewRefreshControlTests: XCTestCase {
    private let webView = WKWebView()
    private let visitable = VisitableViewController(url: URL(string: "https://example.com")!)
    private let delegate = RefreshRequestSpy()
    private let refreshControl = RefreshControlSpy()

    override func setUp() {
        visitable.visitableDelegate = delegate
        visitable.visitableView.refreshControl = refreshControl
    }

    func test_refresh_requestsARefreshOfTheScreenTheWebViewIsOn() {
        visitable.activateVisitableWebView(webView)

        visitable.visitableView.refresh(refreshControl)

        XCTAssertEqual(delegate.refreshRequests, 1)
        XCTAssertEqual(refreshControl.endRefreshingCalls, 0)
    }

    // The removed refresh control still follows the web view's scroll view, so
    // a pull on the next screen starts it refreshing as well.
    func test_refresh_endsTheRefreshOfAScreenTheWebViewHasLeft() {
        visitable.activateVisitableWebView(webView)
        visitable.deactivateVisitableWebView()
        refreshControl.endRefreshingCalls = 0

        visitable.visitableView.refresh(refreshControl)

        XCTAssertEqual(refreshControl.endRefreshingCalls, 1)
        XCTAssertEqual(delegate.refreshRequests, 0)
    }

    func test_refresh_endsTheRefreshOfAScreenThatNoLongerAllowsPullToRefresh() {
        visitable.activateVisitableWebView(webView)
        visitable.visitableView.allowsPullToRefresh = false
        refreshControl.endRefreshingCalls = 0

        visitable.visitableView.refresh(refreshControl)

        XCTAssertEqual(refreshControl.endRefreshingCalls, 1)
        XCTAssertEqual(delegate.refreshRequests, 0)
    }
}

private final class RefreshControlSpy: UIRefreshControl {
    var endRefreshingCalls = 0

    override func endRefreshing() {
        endRefreshingCalls += 1
        super.endRefreshing()
    }
}

private final class RefreshRequestSpy: VisitableDelegate {
    var refreshRequests = 0

    func visitableViewWillAppear(_ visitable: Visitable) {}
    func visitableViewDidAppear(_ visitable: Visitable) {}
    func visitableViewWillDisappear(_ visitable: Visitable) {}
    func visitableViewDidDisappear(_ visitable: Visitable) {}
    func visitableDidRequestReload(_ visitable: Visitable) {}

    func visitableDidRequestRefresh(_ visitable: Visitable) {
        refreshRequests += 1
    }
}
