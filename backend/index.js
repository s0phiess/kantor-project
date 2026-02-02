import express from "express";
import axios from "axios";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import { nanoid } from "nanoid";
import { db, initDb } from "./db_json.js";

const app = express();
import cors from 'cors';

app.use(express.json());
app.use(cors());

const JWT_SECRET = "DEV_SECRET_CHANGE_ME";
const SPREAD = 0.02; 

const nowIso = () => new Date().toISOString();

function auth(req, res, next) {
  const h = req.headers.authorization || "";
  const token = h.startsWith("Bearer ") ? h.slice(7) : null;
  if (!token) return res.status(401).json({ error: "Brak tokenu" });
  try {
    const p = jwt.verify(token, JWT_SECRET);
    req.userId = p.userId;
    next();
  } catch {
    return res.status(401).json({ error: "Nieprawidłowy token" });
  }
}

async function ensureWallet(userId) {
  await db.read();
  let w = db.data.wallets.find((x) => x.user_id === userId);
  if (!w) {
    w = { user_id: userId, pln_balance: 0, updated_at: nowIso() };
    db.data.wallets.push(w);
    await db.write();
  }
  return w;
}

function getPosition(userId, code) {
  return db.data.positions.find((p) => p.user_id === userId && p.currency_code === code);
}
function setPosition(userId, code, amount) {
  let p = getPosition(userId, code);
  if (!p) {
    p = { id: nanoid(), user_id: userId, currency_code: code, amount: 0 };
    db.data.positions.push(p);
  }
  p.amount = amount;
}

app.get("/", (req, res) => res.send("Backend kantoru DZIALA"));

// ===== AUTH =====
app.post("/api/auth/register", async (req, res) => {
  await initDb();
  const { email, password } = req.body || {};
  if (!email || !password || password.length < 6) {
    return res.status(400).json({ error: "Podaj email i haslo (min 6 znakow)" });
  }

  await db.read();
  if (db.data.users.find((u) => u.email === email)) {
    return res.status(400).json({ error: "Email juz istnieje" });
  }

  const userId = nanoid();
  const password_hash = await bcrypt.hash(password, 10);

  db.data.users.push({ id: userId, email, password_hash, created_at: nowIso() });
  db.data.wallets.push({ user_id: userId, pln_balance: 0, updated_at: nowIso() });

  await db.write();
  return res.json({ ok: true });
});

app.post("/api/auth/login", async (req, res) => {
  await initDb();
  const { email, password } = req.body || {};
  if (!email || !password) return res.status(400).json({ error: "Brak danych" });

  await db.read();
  const user = db.data.users.find((u) => u.email === email);
  if (!user) return res.status(401).json({ error: "Zle dane logowania" });

  const ok = await bcrypt.compare(password, user.password_hash);
  if (!ok) return res.status(401).json({ error: "Zle dane logowania" });

  const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: "2h" });
  return res.json({ token });
});

// ===== WALLET =====
app.get("/api/wallet", auth, async (req, res) => {
  await initDb();
  await db.read();

  const w = await ensureWallet(req.userId);
  const positions = db.data.positions
    .filter((p) => p.user_id === req.userId)
    .map((p) => ({ currency_code: p.currency_code, amount: p.amount }));

  return res.json({ plnBalance: w.pln_balance, positions });
});

app.post("/api/wallet/topup", auth, async (req, res) => {
  await initDb();
  const { amount } = req.body || {};
  if (typeof amount !== "number" || amount <= 0) {
    return res.status(400).json({ error: "Kwota musi byc > 0" });
  }

  await db.read();
  const w = await ensureWallet(req.userId);
  w.pln_balance += amount;
  w.updated_at = nowIso();

  db.data.transactions.push({
    id: nanoid(),
    user_id: req.userId,
    type: "DEPOSIT",
    from_currency: null,
    to_currency: null,
    amount_from: amount,
    amount_to: null,
    rate_used: null,
    created_at: nowIso(),
    status: "SUCCESS",
  });

  await db.write();
  return res.json({ ok: true, plnBalance: w.pln_balance });
});

// ===== RATES (NBP) =====
app.get("/api/rates/current", auth, async (req, res) => {
  try {
    const r = await axios.get("https://api.nbp.pl/api/exchangerates/tables/A?format=json");
    const table = r.data?.[0];
    return res.json({
      table: table.table,
      effectiveDate: table.effectiveDate,
      rates: table.rates,
    });
  } catch {
    return res.status(502).json({ error: "Blad pobierania kursow z NBP" });
  }
});

app.get("/api/rates/historical", auth, async (req, res) => {
  const date = req.query.date;
  if (!date) return res.status(400).json({ error: "Podaj date=YYYY-MM-DD" });

  try {
    const r = await axios.get(
      `https://api.nbp.pl/api/exchangerates/tables/A/${date}/?format=json`
    );
    const table = r.data?.[0];
    return res.json({
      table: table.table,
      effectiveDate: table.effectiveDate,
      rates: table.rates,
    });
  } catch {
    return res.status(404).json({ error: "Brak kursow dla tej daty (NBP)" });
  }
});

// ===== EXCHANGE (PLN <-> WALUTA) =====
// body: { side: "BUY"|"SELL", currency: "EUR", amount: 10 }
app.post("/api/exchange", auth, async (req, res) => {
  const { side, currency, amount } = req.body || {};
  if (!["BUY", "SELL"].includes(side)) return res.status(400).json({ error: "side BUY/SELL" });
  if (!currency || typeof currency !== "string") return res.status(400).json({ error: "currency np. EUR" });
  if (typeof amount !== "number" || amount <= 0) return res.status(400).json({ error: "amount > 0" });

  const code = currency.trim().toUpperCase();

  try {
    // kurs mid z NBP
    const r = await axios.get(`https://api.nbp.pl/api/exchangerates/rates/A/${code}/?format=json`);
    const mid = r.data?.rates?.[0]?.mid;
    if (!mid) return res.status(404).json({ error: "Brak kursu" });

    const buyRate = mid * (1 + SPREAD);
    const sellRate = mid * (1 - SPREAD);

    await db.read();
    const w = await ensureWallet(req.userId);

    const pos = getPosition(req.userId, code);
    const curAmount = pos ? pos.amount : 0;

    if (side === "BUY") {
      // kupujesz amount waluty, płacisz w PLN
      const plnNeeded = amount * buyRate;
      if (w.pln_balance < plnNeeded) {
        db.data.transactions.push({
          id: nanoid(),
          user_id: req.userId,
          type: "EXCHANGE_BUY",
          from_currency: "PLN",
          to_currency: code,
          amount_from: plnNeeded,
          amount_to: amount,
          rate_used: buyRate,
          created_at: nowIso(),
          status: "REJECTED",
        });
        await db.write();
        return res.status(400).json({ error: "Brak srodkow PLN" });
      }

      w.pln_balance -= plnNeeded;
      w.updated_at = nowIso();
      setPosition(req.userId, code, curAmount + amount);

      db.data.transactions.push({
        id: nanoid(),
        user_id: req.userId,
        type: "EXCHANGE_BUY",
        from_currency: "PLN",
        to_currency: code,
        amount_from: plnNeeded,
        amount_to: amount,
        rate_used: buyRate,
        created_at: nowIso(),
        status: "SUCCESS",
      });

      await db.write();
      return res.json({ ok: true, rateUsed: buyRate });
    } else {
      // sprzedajesz amount waluty, dostajesz PLN
      if (curAmount < amount) {
        db.data.transactions.push({
          id: nanoid(),
          user_id: req.userId,
          type: "EXCHANGE_SELL",
          from_currency: code,
          to_currency: "PLN",
          amount_from: amount,
          amount_to: 0,
          rate_used: sellRate,
          created_at: nowIso(),
          status: "REJECTED",
        });
        await db.write();
        return res.status(400).json({ error: "Brak srodkow w tej walucie" });
      }

      const plnGained = amount * sellRate;
      w.pln_balance += plnGained;
      w.updated_at = nowIso();
      setPosition(req.userId, code, curAmount - amount);

      db.data.transactions.push({
        id: nanoid(),
        user_id: req.userId,
        type: "EXCHANGE_SELL",
        from_currency: code,
        to_currency: "PLN",
        amount_from: amount,
        amount_to: plnGained,
        rate_used: sellRate,
        created_at: nowIso(),
        status: "SUCCESS",
      });

      await db.write();
      return res.json({ ok: true, rateUsed: sellRate });
    }
  } catch {
    return res.status(502).json({ error: "Blad wymiany / NBP" });
  }
});

// ===== TRANSACTIONS =====
app.get("/api/transactions", auth, async (req, res) => {
  await initDb();
  await db.read();

  const tx = db.data.transactions
    .filter((t) => t.user_id === req.userId)
    .sort((a, b) => (a.created_at < b.created_at ? 1 : -1))
    .slice(0, 200);

  return res.json({ transactions: tx });
});

app.listen(3000, () => console.log("API dziala: http://localhost:3000"));
