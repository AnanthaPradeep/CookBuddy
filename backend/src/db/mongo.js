require("dotenv").config();
const { MongoClient, ObjectId } = require("mongodb");

const uri = process.env.MONGODB_URI || "mongodb://localhost:27017/cookbuddy";
const dbName = uri.split("/").pop().split("?")[0] || "cookbuddy";

let client;
let db;

async function connect() {
  if (db) return db;
  client = new MongoClient(uri);
  await client.connect();
  db = client.db(dbName);
  return db;
}

function getDb() {
  if (!db) throw new Error("MongoDB not connected");
  return db;
}

async function close() {
  if (client) {
    await client.close();
  }
  client = null;
  db = null;
}

module.exports = { connect, getDb, close, ObjectId };
