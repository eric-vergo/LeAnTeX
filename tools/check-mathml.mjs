// Released under Apache 2.0 license as described in the file LICENSE.
// Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
//
// Run after lake build. Check the formulas of the Lean writer in offline Chromium.
// Set PLAYWRIGHT_MODULE to the playwright package path and CHROMIUM to a browser if needed.
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import {createRequire} from "node:module";

const {chromium} = createRequire(import.meta.url)(process.env.PLAYWRIGHT_MODULE || "playwright");
const formulas = [
    ["12³", "MathMLSup", ["12", "3"]],
    ["𝟏𝟐³", "MathMLSup", ["𝟏𝟐", "3"]],
    ["x(1+2)^3", "MathMLSup", ["(", "1", "+", "2", ")", "3"]],
    ["\\Bigl[1+(2+3)^4\\Bigr]^5", "MathMLSup",
        ["[", "1", "+", "(", "2", "+", "3", ")", "4", "]", "5"], ["(", "2", "+", "3", ")", "4"]],
    ["(1+\\bigl[2+3\\bigr]^4)^5", "MathMLSup",
        ["(", "1", "+", "[", "2", "+", "3", "]", "4", ")", "5"], ["[", "2", "+", "3", "]", "4"]],
    ["\\lvert 1+2\\rvert^2", "MathMLSup", ["∣", "1", "+", "2", "∣", "2"]],
    ["\\lVert 1+2\\rVert^2", "MathMLSup", ["∥", "1", "+", "2", "∥", "2"]],
    ["\\bigl(1+2\\bigr]^2", "MathMLSup", ["]", "2"]],
    ["1\\bigr)^3", "MathMLSup", [")", "3"]],
    ["\\lVert 1\\rvert^2", "MathMLSup", ["∣", "2"]],
    ["\\Bigl<1+\\bigl\\lt 2\\bigr>^3\\Bigr\\gt^4", "MathMLSup",
        ["⟨", "1", "+", "⟨", "2", "⟩", "3", "⟩", "4"], ["⟨", "2", "⟩", "3"]],
    ["\\left<1+2\\right\\gt^3", "MathMLSup", ["⟨", "1", "+", "2", "⟩", "3"]],
    ["1\\bigr>^2", "MathMLSup", ["⟩", "2"]],
    ["\\bigl[1\\bigr\\gt^2", "MathMLSup", ["⟩", "2"]],
    ["1<2\\gt 3^4", "MathMLOperator", ["<"], [">"]],
    ["12^3", "MathMLSup", ["12", "3"]],
    ["1{2}^3", "MathMLSup", ["2", "3"]],
    ["\\mathbf{v}=v", "MathMLIdentifier", ["𝐯"], ["𝑣"]],
    ["\\mathbf{12}", "MathMLNumber", ["𝟏𝟐"]],
    ["x=1\\tag{$\\frac{1}{2}$}", "MathMLFraction", ["1", "2"]],
    ["a\\\\b", "MathMLTableRow", ["𝑎"], ["𝑏"]],
    ["\\begin{align}x&=0\\tag{A}\\\\y&=1\\tag*{B}\\\\z&=2\\end{align}",
        "MathMLTableRow", ["𝑥", "=", "0", "(A)"], ["𝑦", "=", "1", "B"], ["𝑧", "=", "2", "(1)"]],
];
const output = execFileSync("lake", ["env", "lean", "--run", "tools/MathML.lean",
    ...formulas.map(([src]) => src)], {encoding: "utf8"}).trim().split("\n");

// The names under each role, in child order. Exclude duplicate inline text boxes.
function contents(nodes, role) {
    const byId = new Map(nodes.map(node => [node.nodeId, node]));
    // Collect the text that the tree exposes for one token or expression.
    function read(node) {
        if (node.role.value === "StaticText") return [node.name.value];
        return node.childIds.flatMap(id => read(byId.get(id)));
    }
    // The protocol lists nodes by depth. Follow child links for reading order.
    function collect(node) {
        const children = node.childIds.flatMap(id => collect(byId.get(id)));
        return !node.ignored && node.role.value === role ? [read(node), ...children] : children;
    }
    return collect(nodes[0]);
}

const browser = await chromium.launch({headless: true, executablePath: process.env.CHROMIUM});
try {
    const page = await browser.newPage({offline: true});
    const session = await page.context().newCDPSession(page);
    const seen = new Set();
    for (const markup of output) {
        await page.setContent(markup);
        const src = await page.locator("annotation").textContent();
        const [, role, ...expected] = formulas.find(([s]) => s === src);
        const display = await page.locator("math").getAttribute("display") === "block";
        const visible = await page.locator("math").evaluate(m => {
            const {width, height} = m.getBoundingClientRect();
            return width > 0 && height > 0 && getComputedStyle(m).visibility === "visible";
        });
        assert(visible, src);
        seen.add(JSON.stringify([src, display]));
        const {nodes} = await session.send("Accessibility.getFullAXTree");
        assert.deepEqual(contents(nodes, role), expected, src);
        assert.equal(contents(nodes, "MathMLMath").length, 1);
    }
    for (const [src] of formulas) {
        assert(seen.has(JSON.stringify([src, true])), src);
        if (!src.includes("\\tag")) assert(seen.has(JSON.stringify([src, false])), src);
    }
    console.log(seen.size, "MathML trees checked in Chromium", browser.version());
} finally {
    await browser.close();
}
