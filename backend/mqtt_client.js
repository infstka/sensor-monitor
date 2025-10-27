import mqtt from "mqtt";
import {WebSocketServer} from "ws";
import {initDB} from "./db.js";
import config from "./config.json" assert {type: "json"};

const db = await initDB();

export function initMQTT(wss) {
    const {host, port, user, password, topic} = config.mqtt;
    
    const client = mqtt.connect(host, {
        port,
        username: user,
        password: password
    });
    
    client.on("connect", () => {
        console.log(`Connected to MQTT broker: ${host}:${port}`);
        client.subscribe(topic, (err) => {
            if (!err) console.log(`Subscribed to topic:`, topic);
        });
    });
    
    client.on("message", async (_, message) => {
        const value = parseFloat(message.toString());
        if (!isNaN(value)) {
            const now = new Date();
            const offsetMs = now.getTimezoneOffset() * 60000;
            const local = new Date(now - offsetMs);
            const formatted = local.toISOString().slice(0, 19).replace('T', ' ');
            
            await db.run("INSERT INTO temperature_readings (value, timestamp) VALUES (?, ?)", [value, formatted]);
            console.log(`Stored value:`, value);
            
            const data = JSON.stringify({ value, timestamp: formatted });
            wss.clients.forEach((client) => {
                if (client.readyState === 1) client.send(data);
            });
        }
    });
    
    client.on("error", (err) => {
       console.error("MQTT connection error:", err.message); 
    });
}