// DEMO ONLY: all data stays in this browser. A real shop needs a server.
const $ = (id) => document.getElementById(id);
const read = (k, d) => { try { return JSON.parse(localStorage.getItem(k)) || d; } catch { return d; } };
const write = (k, v) => localStorage.setItem(k, JSON.stringify(v));
const say = (t) => { $("msg").textContent = t; };
const currentUser = () => read("chapang_users", {})[read("chapang_session", "")];
const myOrders = () => read("chapang_orders", []).filter((o) => o.owner === currentUser().email);

async function hash(text) {
  const buf = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return Array.from(new Uint8Array(buf), (b) => b.toString(16).padStart(2, "0")).join("");
}
function fillCheckout(u) {
  write("chapang_checkout", { name: u.name, email: u.email, phone: u.phone, address: u.address,
    payment: read("chapang_checkout", {}).payment || "Credit Card" });
}
function startSession(u) {
  write("chapang_session", u.email);
  fillCheckout(u);
  location.href = "my-account.html";
}
function requireLogin() {
  if (!currentUser()) location.replace("login.html");
  return currentUser();
}
function addRow(parent, left, right, href) {
  const row = document.createElement("div");
  row.className = "row";
  const a = document.createElement(href ? "a" : "span");
  if (href) a.href = href;
  a.textContent = left;
  const b = document.createElement("span");
  b.textContent = right;
  row.append(a, b);
  parent.append(row);
}
