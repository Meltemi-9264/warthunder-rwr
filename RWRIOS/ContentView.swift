import SwiftUI
import WebKit
import UIKit

final class RWRWebView: UIView {
    let webView: WKWebView

    override init(frame: CGRect) {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        if #available(iOS 14.0, *) {
            config.defaultWebpagePreferences.allowsContentJavaScript = true
        }
        webView = WKWebView(frame: frame, configuration: config)
        super.init(frame: frame)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 3/255, green: 6/255, blue: 4/255, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.scrollView.isScrollEnabled = true
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(webView)
        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: trailingAnchor),
            webView.topAnchor.constraint(equalTo: topAnchor),
            webView.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        // 让 JS 的 100vh / 安全区可用
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        // 禁止长按弹出菜单/选择，像原生 App 一样
        webView.allowsLinkPreview = false
        loadIndex()
    }

    required init?(coder: NSCoder) { fatalError() }

    func loadIndex() {
        guard let url = Bundle.main.url(forResource: "index", withExtension: "html") else { return }
        webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
    }
}

struct RWRWebViewRepresentable: UIViewRepresentable {
    func makeUIView(context: Context) -> RWRWebView { RWRWebView(frame: .zero) }
    func updateUIView(_ uiView: RWRWebView, context: Context) {}
}

struct ContentView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            RWRWebViewRepresentable()
                .ignoresSafeArea()
        }
        .statusBarHidden(true)
        .modifier(HideHomeIndicator())
    }
}

struct HideHomeIndicator: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content.persistentSystemOverlays(.hidden)
        } else {
            content
        }
    }
}
