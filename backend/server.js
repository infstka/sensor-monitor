import express from "express";
import cors from "cors";
import {WebSocketServer} from "ws";
import {initDB} from "./db.js";
import {initMQTT} from "./mqtt_client.js";
import config from "./config.json" assert {type: "json"};
import path from "path";
import {fileURLToPath} from "url";

const app = express();
app.use(cors());

const db = await initDB();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const webPath = path.join(__dirname, "build/web");

app.get("/data", async (req, res) => {
    const rows = await db.all("SELECT * FROM temperature_readings ORDER BY timestamp ASC");
    res.json(rows);
});

app.use(express.static(path.join(__dirname, "build/web")));
app.use((req, res, next) => {
  res.sendFile(path.join(webPath, "index.html"));
});

const server = app.listen(config.server.port, () => {
    console.log(`HTTP server running on port ${config.server.port}`);
});

const wss = new WebSocketServer({server});
initMQTT(wss);