import SwiftUI
import WebKit

@main
struct SealMirielZHApp: App {
    var body: some Scene {
        WindowGroup {
            GameWebView()
                .ignoresSafeArea()
                .statusBarHidden(true)
                .preferredColorScheme(.dark)
        }
    }
}

struct GameWebView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let contentController = WKUserContentController()

        let bootstrap = """
        (() => {
          if (location.origin !== 'https://seal-miriel.my.id') return;
          const route = location.pathname.replace(/\\/$/, '');
          if (route !== '/play' && route !== '/login') return;

          const key = 'playinnow-seal-miriel-zh-tw';
          const runtimeURL = 'https://cdn.jsdelivr.net/gh/ec7539518yz/seal-miriel-zh-tw@main/seal-miriel-bookmark-runtime.js';

          try {
            sessionStorage.setItem(key, '1');
          } catch (e) {
            console.error('[Seal 繁中] 無法設定啟動標記', e);
            return;
          }

          const start = () => {
            if (window.__sealMirielNativeRuntimeStarted) return;
            window.__sealMirielNativeRuntimeStarted = true;
            import(runtimeURL)
              .then(mod => {
                if (typeof mod.default !== 'function') {
                  throw new Error('找不到 Runtime 啟動函式');
                }
                return mod.default();
              })
              .then(() => console.log('[Seal 繁中] Runtime 已啟動'))
              .catch(err => {
                window.__sealMirielNativeRuntimeStarted = false;
                console.error('[Seal 繁中] Runtime 載入失敗', err);
              });
          };

          if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', start, { once: true });
          } else {
            start();
          }
        })();
        """

        let userScript = WKUserScript(
            source: bootstrap,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
        contentController.addUserScript(userScript)

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = contentController
        configuration.websiteDataStore = .default()

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = false
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.allowsBackForwardNavigationGestures = true

        webView.load(URLRequest(url: URL(string: "https://seal-miriel.my.id/play")!))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
