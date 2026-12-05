# Shared Greek text engine

`greek-text.js` is the canonical ES5 implementation. No DOM, filesystem, network, or platform dependency is required to normalize text.

Node.js:
```js
const greek = require('./core/greek-text.js');
console.log(greek.normalize('25€ και Windows 11'));
console.log(greek.split('Ένα μικρό κείμενο.', 300));
```

Browser: load `web/greek-text.js` and use `window.DwreanGreekText`.

- `normalize(text, custom)`: converts Greek numbers, dates, common abbreviations and custom pronunciations; custom is an array of [term, pronunciation] pairs.
- `split(text, limit)`: returns ordered objects with text, raw, and pause (milliseconds); default limit 300.
- `number(value, gender)`: converts a numeric string; gender may be n, f or m.

Edit the canonical core, not the generated bundles. Run `node scripts/build-web.js`, then `node scripts/build-web.js --check`, `node tests/text-engine.test.js` and `node tests/browser-text.test.js`. The legacy Windows bundle is generated as UTF-16LE with BOM. The browser bundle is UTF-8. Both use the same rules.

The engine prepares text for synthesis; it does not generate audio.
