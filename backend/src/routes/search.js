const express = require("express");
const { getDb } = require("../db/mongo");
const { getPagination } = require("../utils/pagination");
const { mapDish } = require("../utils/transform");
const { searchQuerySchema } = require("../utils/validators");

const router = express.Router();

router.get("/search", async (req, res, next) => {
  try {
    const parsed = searchQuerySchema.safeParse(req.query);
    if (!parsed.success) {
      return res.status(400).json({ error: "Invalid query" });
    }

    const { q, lang } = parsed.data;
    const { page, limit, skip } = getPagination(req.query);

    const db = getDb();
    const collection = db.collection("dishes");
    const regex = new RegExp(q, "i");
    const languages = lang ? [lang] : ["en", "ta", "ml", "hi"];

    const nameOr = languages.map((code) => ({ [`name.${code}`]: regex }));
    const ingredientOr = languages.map((code) => ({
      ingredients: { $elemMatch: { [`name.${code}`]: regex } },
    }));

    const filter = {
      $or: [
        ...nameOr,
        ...ingredientOr,
        { cuisine: regex },
        { region: regex },
        { country: regex },
      ],
    };

    const [items, total] = await Promise.all([
      collection
        .find(filter)
        .sort({ updatedAt: -1 })
        .skip(skip)
        .limit(limit)
        .toArray(),
      collection.countDocuments(filter),
    ]);

    res.json({
      page,
      limit,
      total,
      data: items.map(mapDish),
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
