const express = require("express");
const { getDb } = require("../db/mongo");

const router = express.Router();

router.get("/regions", async (req, res, next) => {
  try {
    const db = getDb();
    const values = await db.collection("dishes").distinct("region");
    const data = values
      .filter(Boolean)
      .sort()
      .map((name) => ({ id: slugify(name), name }));
    res.json({ data });
  } catch (err) {
    next(err);
  }
});

function slugify(value) {
  return value
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/(^-|-$)/g, "");
}

module.exports = router;
