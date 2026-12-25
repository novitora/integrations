import assert from "node:assert/strict";
import { test } from "node:test";
import { hello } from "../index.mjs";

test("hello", () => assert.equal(hello(), "hello"));
