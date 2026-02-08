const express = require("express");
const { getDb } = require("../db/mongo");
const { countriesQuerySchema } = require("../utils/validators");

const router = express.Router();

router.get("/countries", async (req, res, next) => {
  try {
    const parsed = countriesQuerySchema.safeParse(req.query);
    if (!parsed.success) {
      return res.status(400).json({ error: "Invalid query" });
    }

    const { region } = parsed.data;
    const db = getDb();
    const filter = region ? { region } : {};
    const values = await db.collection("dishes").distinct("country", filter);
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
