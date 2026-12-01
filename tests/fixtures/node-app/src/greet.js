// A greeting that never trusts its input: trims it, caps its length, falls back when empty.
export function greet(name) {
  const clean = String(name ?? "").trim().slice(0, 40);
  return clean ? `Hello, ${clean}!` : "Hello there!";
}
