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
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let contentController = WKUserContentController()
        let bootstrap = """
        (() => {
          if (location.origin !== 'https://seal-miriel.my.id') return;
          const route = location.pathname.replace(/\\/$/, '');
          if (route !== '/play' && route !== '/login') return;

          const key = 'playinnow-seal-miriel-zh-tw';
          const runtimeURL = 'https://cdn.jsdelivr.net/gh/ec7539518yz/seal-miriel-zh-tw@eec8f89165fd46467c8674af7e9a400c8d16bf3b/seal-miriel-bookmark-runtime.js';

          try { sessionStorage.setItem(key, '1'); }
          catch (e) { console.error('[Seal 繁中] sessionStorage 失敗', e); return; }

          // Capture failed images/scripts/stylesheets without changing the game's requests.
          window.addEventListener('error', event => {
            const target = event.target;
            if (target && target !== window && (target.src || target.href)) {
              console.error('[Seal 資源載入失敗]', target.tagName, target.src || target.href);
            } else if (event.message) {
              console.error('[Seal JavaScript 錯誤]', event.message, event.filename, event.lineno);
            }
          }, true);
          window.addEventListener('unhandledrejection', event => {
            console.error('[Seal Promise 錯誤]', event.reason);
          });

          const start = () => {
            if (window.__sealMirielNativeRuntimeStarted) return;
            window.__sealMirielNativeRuntimeStarted = true;
            import(runtimeURL)
              .then(mod => {
                if (typeof mod.default !== 'function') throw new Error('找不到 Runtime 啟動函式');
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
          } else { start(); }
        })();
        """

        contentController.addUserScript(WKUserScript(
            source: bootstrap,
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        ))

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = contentController
        configuration.websiteDataStore = .default()
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = false
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        if #available(iOS 16.4, *) { webView.isInspectable = true }

        context.coordinator.attach(to: webView)
        webView.load(URLRequest(
            url: URL(string: "https://seal-miriel.my.id/play")!,
            cachePolicy: .useProtocolCachePolicy,
            timeoutInterval: 90
        ))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        private weak var webView: WKWebView?
        private var coverView: UIImageView?
        private var recoveryAttempts = 0

        func attach(to webView: WKWebView) {
            self.webView = webView
            showCover()
        }

        private func showCover() {
            guard let webView, coverView == nil else { return }
            let imageView = UIImageView()
            imageView.contentMode = .scaleAspectFit
            imageView.backgroundColor = UIColor(red: 0.98, green: 0.94, blue: 0.83, alpha: 1)

            // The bundled artwork is optional; the app must still build if it is not present.
            if let path = Bundle.main.path(forResource: "SplashCover", ofType: "jpg"),
               let image = UIImage(contentsOfFile: path) {
                imageView.image = image
            } else {
                let title = UILabel()
                title.text = "Seal Miriel 繁中"
                title.textColor = UIColor(red: 0.30, green: 0.19, blue: 0.12, alpha: 1)
                title.font = .boldSystemFont(ofSize: 28)
                title.textAlignment = .center
                title.translatesAutoresizingMaskIntoConstraints = false
                imageView.addSubview(title)
                NSLayoutConstraint.activate([
                    title.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
                    title.centerYAnchor.constraint(equalTo: imageView.centerYAnchor)
                ])
            }

            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.isUserInteractionEnabled = false
            webView.addSubview(imageView)
            NSLayoutConstraint.activate([
                imageView.leadingAnchor.constraint(equalTo: webView.leadingAnchor),
                imageView.trailingAnchor.constraint(equalTo: webView.trailingAnchor),
                imageView.topAnchor.constraint(equalTo: webView.topAnchor),
                imageView.bottomAnchor.constraint(equalTo: webView.bottomAnchor)
            ])
            coverView = imageView
        }

        private func hideCover() {
            guard let coverView else { return }
            UIView.animate(withDuration: 0.25, animations: {
                coverView.alpha = 0
            }, completion: { _ in coverView.removeFromSuperview() })
            self.coverView = nil
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            recoveryAttempts = 0
            webView.evaluateJavaScript("""
              (() => {
                const rows = performance.getEntriesByType('resource');
                const slow = rows.filter(x => x.duration > 1500)
                  .sort((a,b) => b.duration-a.duration).slice(0,12)
                  .map(x => ({name:x.name, ms:Math.round(x.duration), bytes:x.transferSize || 0}));
                console.log('[Seal 資源效能]', JSON.stringify({count:rows.length, slow}));
              })();
            """)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { self.hideCover() }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("[Seal 繁中] 導航失敗：\\(error.localizedDescription)")
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("[Seal 繁中] 載入失敗：\\(error.localizedDescription)")
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            print("[Seal 繁中] WebContent 程序終止")
            guard recoveryAttempts < 2 else {
                print("[Seal 繁中] 已達自動恢復上限，避免無限重載")
                return
            }
            recoveryAttempts += 1
            showCover()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { webView.reload() }
        }
    }
}
