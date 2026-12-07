
// ==UserScript==
// @name         Seal Miriel 繁體中文
// @namespace    https://github.com/ec7539518yz/seal-miriel-zh-tw
// @version      1.0.1
// @description  自動載入 Seal Miriel 繁體中文 Runtime
// @match        https://seal-miriel.my.id/play*
// @match        https://seal-miriel.my.id/login*
// @run-at       document-idle
// @inject-into  page
// @grant        none
// ==/UserScript==

(() => {
  'use strict';

  const startedKey = '__sealMirielZhTwUserscriptStarted__';

  if (window[startedKey]) return;
  window[startedKey] = true;

  const sessionKey = 'playinnow-seal-miriel-zh-tw';

  const runtimeUrl =
    'https://cdn.jsdelivr.net/gh/ec7539518yz/seal-miriel-zh-tw@main/seal-miriel-bookmark-runtime.js';

  function showStatus(message) {
    let el = document.getElementById('seal-zh-userscript-status');

    if (!el) {
      el = document.createElement('div');
      el.id = 'seal-zh-userscript-status';
      el.style.cssText =
        'position:fixed;top:16px;left:50%;transform:translateX(-50%);' +
        'z-index:2147483647;background:#222;color:white;padding:12px 16px;' +
        'border-radius:10px;font:14px sans-serif;';
      (document.body || document.documentElement).appendChild(el);
    }

    el.textContent = message;
  }

  try {
    sessionStorage.setItem(sessionKey, '1');

    if (sessionStorage.getItem(sessionKey) !== '1') {
      throw new Error('無法設定啟動標記');
    }
  } catch (error) {
    showStatus('繁中啟動標記失敗：' + error.message);
    return;
  }

  showStatus('Seal Miriel 繁中 Runtime 載入中…');

  import(runtimeUrl)
    .then(module => {
      if (typeof module.default !== 'function') {
        throw new Error('找不到 Runtime 啟動函式');
      }

      return module.default();
    })
    .then(() => {
      showStatus('繁體中文 Runtime 已啟動！');

      setTimeout(() => {
        document.getElementById(
          'seal-zh-userscript-status'
        )?.remove();
      }, 5000);
    })
    .catch(error => {
      console.error('[Seal Miriel 繁中]', error);
      showStatus('繁中載入失敗：' + error.message);
    });
})();
