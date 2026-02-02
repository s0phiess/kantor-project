import { Low } from "lowdb";
import { JSONFile } from "lowdb/node";

const adapter = new JSONFile("./kantor.json");
export const db = new Low(adapter, {
  users: [],
  wallets: [],
  positions: [],
  transactions: [],
});

export async function initDb() {
  await db.read();
  db.data ||= { users: [], wallets: [], positions: [], transactions: [] };
  await db.write();
}
