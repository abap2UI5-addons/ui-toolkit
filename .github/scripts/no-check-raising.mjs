#!/usr/bin/env node
/*
 * no-check-raising.mjs - fails when a RAISING clause names an exception class
 * of the category CX_NO_CHECK.
 *
 *   node .github/scripts/no-check-raising.mjs [dir ...]     (default: src)
 *
 * NetWeaver 7.50 and below refuse such a clause: the class does not activate
 * with "The class ... was not derived from either CX_STATIC_CHECK or
 * CX_DYNAMIC_CHECK" (ui-toolkit#57). 7.55 and ABAP Cloud accept it, and
 * abaplint up to 2.120.137 does not check the category of a RAISING exception
 * - the v750 lint, the ABAP Cloud lint and the 7.02 downport all passed while
 * 38 such clauses were in the code. check_syntax reports it from
 * abaplint/abaplint#4985 on (the release after 2.120.137); once the pin of
 * @abaplint/cli is past it, this script can go.
 *
 * A CX_NO_CHECK exception needs no declaration: it propagates out of any
 * method. Say in the ABAP Doc that the method raises it ("Raises ...:"),
 * not with @raising, which names a declared exception.
 *
 * The classes of the category are CX_NO_CHECK and every class of the scanned
 * directories that inherits from one, over any number of levels.
 */
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join, relative } from "node:path";

const dirs = process.argv.slice(2).length ? process.argv.slice(2) : ["src"];

function walk(dir, out = []) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walk(p, out);
    else if (name.endsWith(".abap")) out.push(p);
  }
  return out;
}

// the code of a line without its comment - a full-line comment starts with *,
// an end-of-line comment with " outside a literal
function code(line) {
  if (line.startsWith("*")) return "";
  let quote = null;
  for (let i = 0; i < line.length; i++) {
    const c = line[i];
    if (quote) {
      if (c === quote) quote = null;
    } else if (c === "'" || c === "`" || c === "|") quote = c;
    else if (c === '"') return line.slice(0, i);
  }
  return line;
}

const files = dirs.flatMap((d) => walk(d));
const sources = files.map((f) => ({
  file: f,
  lines: readFileSync(f, "utf8").replace(/^﻿/, "").replace(/\r/g, "").split("\n").map(code),
}));

// class -> superclass, from every CLASS ... DEFINITION ... INHERITING FROM
const parent = new Map();
for (const { lines } of sources) {
  const text = lines.join("\n");
  for (const m of text.matchAll(
    /\bCLASS\s+([\w/]+)\s+DEFINITION\b[^.]*?\bINHERITING\s+FROM\s+([\w/]+)/gi,
  ))
    parent.set(m[1].toLowerCase(), m[2].toLowerCase());
}
const noCheck = new Set(["cx_no_check"]);
for (let grown = true; grown; ) {
  grown = false;
  for (const [cls, sup] of parent)
    if (!noCheck.has(cls) && noCheck.has(sup)) {
      noCheck.add(cls);
      grown = true;
    }
}

// every RAISING clause, up to the end of its statement
let findings = 0;
for (const { file, lines } of sources) {
  for (let i = 0; i < lines.length; i++) {
    const at = lines[i].search(/\bRAISING\b/i);
    if (at < 0) continue;
    let clause = lines[i].slice(at + "RAISING".length);
    let j = i;
    while (!clause.includes(".") && j + 1 < lines.length) clause += " " + lines[++j];
    clause = clause.slice(0, clause.indexOf(".") < 0 ? undefined : clause.indexOf("."));
    // RESUMABLE( cx ) names the class too
    for (const name of clause.replace(/[()]/g, " ").split(/\s+/)) {
      if (!noCheck.has(name.toLowerCase())) continue;
      console.log(
        `${relative(process.cwd(), file)}:${i + 1}: RAISING ${name} - a CX_NO_CHECK exception; 7.50 and below refuse it in RAISING, drop it from the clause`,
      );
      findings++;
    }
    i = j;
  }
}

console.log(
  `no-check-raising: ${noCheck.size} CX_NO_CHECK class(es), ${files.length} file(s), ${findings} finding(s)`,
);
process.exit(findings ? 1 : 0);
