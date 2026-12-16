// Released under Apache 2.0 license as described in the file LICENSE.
// Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
//
// Run with the generated html-multi directory. PLAYWRIGHT_MODULE and CHROMIUM are optional.
import assert from "node:assert/strict";
import {realpathSync, statSync} from "node:fs";
import {createRequire} from "node:module";
import {resolve, sep} from "node:path";

const {chromium} = createRequire(import.meta.url)(process.env.PLAYWRIGHT_MODULE || "playwright");
const root = realpathSync(process.argv[2]);
const base = "https://manual.invalid/LeAnTeX/";

// Serve only files below the generated site. No HTTP server or outbound requests are needed.
async function serve(route) {
    const url = route.request().url();
    if (!url.startsWith(base)) return route.abort();
    const name = decodeURIComponent(new URL(url).pathname.slice("/LeAnTeX/".length));
    const file = realpathSync(resolve(root, name.endsWith("/") ? name + "index.html" : name));
    assert.ok(file.startsWith(root + sep) && statSync(file).isFile());
    await route.fulfill({path: file});
}

// Compare the actual foreground and its opaque backing, including the root behind the footer.
function contrast(foreground, background) {
    // Linear relative luminance for an sRGB color.
    function luminance(rgb) {
        assert.match(rgb, /^rgb\(/);
        const [r, g, b] = rgb.match(/\d+/g).map(v => Number(v) / 255)
            .map(v => v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);
        return 0.2126 * r + 0.7152 * g + 0.0722 * b;
    }
    const a = luminance(foreground), b = luminance(background);
    return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
}

// Use real controls and wait for the fonts of both the chapter and its sample frame.
async function inspect(page, chapter, selector, theme, medium) {
    await page.setViewportSize({width: 1280, height: 920});
    await page.emulateMedia({media: "screen"});
    await page.goto(base + chapter + "/");
    await page.locator('[data-theme-choice="' + theme + '"]').click();
    await page.setViewportSize({width: medium === "print" ? 780 : 320, height: 920});
    await page.emulateMedia({media: medium});
    const target = page.locator(selector).first();
    if (medium === "print" && selector.startsWith(".prev-next-buttons")) {
        assert.equal(await target.isVisible(), false);
    } else {
        await target.scrollIntoViewIfNeeded();
    }
    if (chapter === "Licenses") await target.click();
    if (chapter === "Guide/Back-Ends") {
        const body = page.frameLocator("iframe.ltx-frame").locator("body");
        const sample = await body.evaluate(async el => {
            await document.fonts.ready;
            const colors = new Set();
            const nodes = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
            while (nodes.nextNode()) {
                const node = nodes.currentNode;
                if (node.textContent.trim() && node.parentElement.checkVisibility()) {
                    colors.add(getComputedStyle(node.parentElement).color);
                }
            }
            const loaded = [...document.fonts].filter(f => f.status === "loaded");
            return [el.innerText.length, loaded.length, [...colors]];
        });
        console.log("frame", sample);
        assert.ok(sample[0] > 0 && sample[1] > 0);
        assert.ok(sample[2].length > 0);
        const backing = await target.evaluate(el => getComputedStyle(el).backgroundColor);
        for (const color of sample[2]) assert.ok(contrast(color, backing) >= 4.5);
    }
    const state = await page.evaluate(async () => {
        await document.fonts.ready;
        const pairs = [];
        for (const sel of [".ltx-paper", ".ltx-licence[open] pre", ".ltx-footer a"]) {
            const el = document.querySelector(sel);
            if (!el) continue;
            const bg = el.closest("footer") ? document.documentElement : el;
            pairs.push([getComputedStyle(el).color, getComputedStyle(bg).backgroundColor]);
        }
        const overflow = document.documentElement.scrollWidth - innerWidth;
        return {overflow, pairs};
    });
    console.log(chapter, theme, medium, state.overflow, state.pairs);
    return state.overflow === 0 && state.pairs.every(pair => contrast(...pair) >= 4.5);
}

const browser = await chromium.launch({headless: true, executablePath: process.env.CHROMIUM});
try {
    const page = await browser.newPage({offline: true, reducedMotion: "reduce"});
    await page.route("**/*", serve);
    const failures = [];
    for (const [chapter, selector] of [
        ["API-Reference", ".section-toc a"],
        ["API-Reference/LeAnTeX___Data___HyphenEnglish", ".ltx-src a"],
        ["API-Reference/LeAnTeX___Text___LineBreak", ".prev-next-buttons a"],
        ["Guide/Labels___-Built-in-Fonts-and-Pieces", "table.tabular"],
        ["Licenses", ".ltx-licence summary"],
        ["Getting-Started", ".ltx-paper"],
        ["Guide/Back-Ends", "iframe.ltx-frame"],
    ]) {
        const modes = [["light", "screen"], ["dark", "screen"], ["dark", "print"]];
        for (const [theme, medium] of modes) {
            if (!await inspect(page, chapter, selector, theme, medium)) {
                failures.push([chapter, theme, medium]);
            }
        }
    }
    assert.deepEqual(failures, []);
} finally {
    await browser.close();
}
