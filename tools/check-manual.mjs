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

// A hidden cue can still be announced as the region's description. Check both channels.
async function checkScrollCue(session, narrow) {
    const {nodes} = await session.send("Accessibility.getFullAXTree");
    const exposed = nodes.filter(node => !node.ignored);
    const region = exposed.find(node => node.role.value === "region" &&
        node.name?.value === "Built-in font sets");
    assert.ok(region);
    const cue = "Scroll horizontally to see all columns.";
    const text = exposed.filter(node => node.role.value === "StaticText" &&
        node.name?.value === cue);
    const description = region.description?.value;
    console.log("Scroll cue", {narrow, count: text.length, description});
    assert.equal(text.length, narrow ? 1 : 0);
    if (!narrow) assert.ok(!description);
}

// Check the native table after font loading. Reach the last column without moving the page.
async function checkFontTable(page, session, narrow) {
    const region = page.getByRole("region", {name: "Built-in font sets"});
    const table = region.getByRole("table", {name: "Font imports and program sizes", exact: true});
    assert.equal(await table.count(), 1, "Expected one named font table in its scroll region");
    assert.deepEqual(await table.getByRole("columnheader").allTextContents(),
        ["Import", "Value", "Files", "Size in a program"]);
    assert.equal(await table.getByRole("row").count(), 7);
    const sizes = table.locator("td:last-child");
    assert.deepEqual(await sizes.allTextContents(),
        ["7.1 MB", "8.9 MB", "15.1 MB", "13.2 MB", "10.3 MB", "18.4 MB"]);
    await checkScrollCue(session, narrow);
    const wrapper = page.locator(".ltx-font-scroll");
    assert.equal(await wrapper.locator(":scope > *").count(), 1);
    assert.equal(await wrapper.locator(":scope > table").count(), 1);
    if (!narrow) {
        assert.equal(await page.locator(".ltx-font-cue").isVisible(), false);
        assert.equal(await wrapper.evaluate(el => {
            el.focus();
            return document.activeElement === el;
        }), false);
        return;
    }
    assert.equal(await region.count(), 1);
    assert.ok(await table.locator("th, td:last-child, td code").evaluateAll(cells =>
        cells.every(cell => {
            const range = document.createRange();
            range.selectNodeContents(cell.querySelector("p") || cell);
            const lines = new Set(Array.from(range.getClientRects(), rect => Math.round(rect.y)));
            return lines.size <= (cell.tagName === "TH" ? 2 : 1);
        })));
    // Keep the pointer away from declaration hovers while the page moves under the keyboard.
    await page.mouse.move(4, 160);
    await page.locator('main a.ltx-file[href$="/fonts/newcomputermodern"]').first().focus();
    for (let i = 0; i < 8 && !await region.evaluate(el => el === document.activeElement); ++i) {
        await page.keyboard.press("Tab");
    }
    assert.ok(await region.evaluate(el => el === document.activeElement &&
        parseFloat(getComputedStyle(el).outlineWidth) >= 2 && el.scrollWidth > el.clientWidth));
    assert.ok(await page.locator(".ltx-font-cue").isVisible());
    const lastVisible = () => region.evaluate(el => {
        const box = el.getBoundingClientRect();
        const last = el.querySelector("th:last-child").getBoundingClientRect();
        return last.left >= box.left && last.right <= box.right + 1;
    });
    assert.equal(await lastVisible(), false);
    for (let i = 0; i < 40 && !await lastVisible(); ++i) {
        await page.keyboard.press("ArrowRight");
        await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => resolve())));
    }
    await page.waitForFunction(() => {
        const el = document.querySelector(".ltx-font-scroll");
        return el.querySelector("th:last-child").getBoundingClientRect().right <=
            el.getBoundingClientRect().right + 1;
    }, null, {timeout: 3000});
    assert.ok(await lastVisible());
    assert.ok(await region.evaluate(el => {
        const cell = el.querySelector("tr:last-child td:last-child");
        cell.scrollIntoView({block: "center", inline: "nearest"});
        const box = cell.getBoundingClientRect();
        const hit = document.elementFromPoint(box.left + box.width / 2, box.top + box.height / 2);
        return document.activeElement === el && cell.contains(hit);
    }));
    assert.equal(await page.evaluate(() => window.scrollX), 0);
}

// Use real controls and wait for the fonts of both the chapter and its sample frame.
async function inspect(page, session, chapter, selector, theme, medium) {
    await page.setViewportSize({width: 1280, height: 920});
    await page.emulateMedia({media: "screen"});
    await page.goto(base + chapter + "/");
    const choice = page.locator('[data-theme-choice="' + theme + '"]');
    await choice.click();
    assert.equal(await choice.getAttribute("aria-checked"), "true");
    if (chapter.startsWith("Guide/Labels")) {
        await page.evaluate(() => document.fonts.ready);
        await checkFontTable(page, session, false);
    }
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
    if (chapter.startsWith("Guide/Labels")) await checkFontTable(page, session, medium === "screen");
    console.log(chapter, theme, medium, state.overflow, state.pairs);
    return state.overflow === 0 && state.pairs.every(pair => contrast(...pair) >= 4.5);
}

const browser = await chromium.launch({headless: true, executablePath: process.env.CHROMIUM});
try {
    const page = await browser.newPage({offline: true, reducedMotion: "reduce"});
    // Keep one session until browser shutdown. Detaching resets print emulation.
    const session = await page.context().newCDPSession(page);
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
            if (!await inspect(page, session, chapter, selector, theme, medium)) {
                failures.push([chapter, theme, medium]);
            }
        }
    }
    assert.deepEqual(failures, []);
} finally {
    await browser.close();
}
