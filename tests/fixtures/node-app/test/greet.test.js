import { test } from "node:test";
import assert from "node:assert/strict";
import { greet } from "../src/greet.js";

test("greets by name", () => assert.equal(greet("Ada"), "Hello, Ada!"));
test("trims spaces", () => assert.equal(greet("  Ada  "), "Hello, Ada!"));
test("falls back when empty", () => assert.equal(greet("   "), "Hello there!"));
test("falls back when missing", () => assert.equal(greet(undefined), "Hello there!"));
test("caps very long names", () => assert.equal(greet("x".repeat(100)).length, "Hello, !".length + 40));
