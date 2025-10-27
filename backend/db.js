import sqlite3 from "sqlite3";
import {open} from "sqlite";

export async function initDB() {
    const db = await open({
        filename: "./data.db",
        driver: sqlite3.Database
    });
    
    await db.exec(`
      CREATE TABLE IF NOT EXISTS temperature_readings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        value REAL,
        timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
    )
`);
    return db;
}