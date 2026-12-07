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
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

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

        context.coordinator.attach(to: webView)
        webView.load(URLRequest(url: URL(string: "https://seal-miriel.my.id/play")!,
                                cachePolicy: .useProtocolCachePolicy,
                                timeoutInterval: 60))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        private weak var webView: WKWebView?
        private var coverView: UIImageView?
        private var hasFinishedFirstLoad = false

        func attach(to webView: WKWebView) {
            self.webView = webView
            showCover()
        }

        private func showCover() {
            guard let webView, coverView == nil,
                  let data = Data(base64Encoded: SplashCover.imageBase64),
                  let image = UIImage(data: data) else { return }

            let imageView = UIImageView(image: image)
            imageView.contentMode = .scaleAspectFit
            imageView.backgroundColor = UIColor(red: 0.98, green: 0.94, blue: 0.83, alpha: 1)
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
            }, completion: { _ in
                coverView.removeFromSuperview()
            })
            self.coverView = nil
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            hasFinishedFirstLoad = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.hideCover()
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("[Seal 繁中] 導航失敗：\\(error.localizedDescription)")
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("[Seal 繁中] 載入失敗：\\(error.localizedDescription)")
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            print("[Seal 繁中] WebContent 程序已終止，嘗試重新載入")
            showCover()
            webView.reload()
        }
    }
}
