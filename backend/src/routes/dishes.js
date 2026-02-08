const express = require("express");
const { getDb, ObjectId } = require("../db/mongo");
const { getPagination } = require("../utils/pagination");
const { mapDish } = require("../utils/transform");
const { dishesQuerySchema } = require("../utils/validators");

const router = express.Router();
const cache = new Map();
const CACHE_TTL_MS = 60 * 1000;

function getCached(key) {
  const cached = cache.get(key);
  if (!cached) return null;
  if (Date.now() - cached.timestamp > CACHE_TTL_MS) {
    cache.delete(key);
    return null;
  }
  return cached.value;
}

function setCached(key, value) {
  cache.set(key, { value, timestamp: Date.now() });
}

router.get("/dishes", async (req, res, next) => {
  try {
    const parsed = dishesQuerySchema.safeParse(req.query);
    if (!parsed.success) {
      return res.status(400).json({ error: "Invalid query" });
    }

    const { page, limit, skip } = getPagination(req.query);
    const {
      region,
      country,
      cuisine,
      difficulty,
      maxCookTime,
      isVeg,
      isPopular,
    } = parsed.data;

    const filter = {
      ...(region ? { region } : {}),
      ...(country ? { country } : {}),
      ...(cuisine ? { cuisine } : {}),
      ...(difficulty ? { difficulty } : {}),
      ...(maxCookTime ? { cookTime: { $lte: Number(maxCookTime) } } : {}),
      ...(isVeg ? { isVeg: isVeg === "true" } : {}),
      ...(isPopular ? { isPopular: isPopular === "true" } : {}),
    };

    const cacheKey = JSON.stringify({ filter, page, limit });
    if (isPopular === "true") {
      const cached = getCached(cacheKey);
      if (cached) return res.json(cached);
    }

    const db = getDb();
    const collection = db.collection("dishes");

    const [items, total] = await Promise.all([
      collection
        .find(filter)
        .sort({ updatedAt: -1 })
        .skip(skip)
        .limit(limit)
        .toArray(),
      collection.countDocuments(filter),
    ]);

    const response = {
      page,
      limit,
      total,
      data: items.map(mapDish),
    };

    if (isPopular === "true") {
      setCached(cacheKey, response);
    }

    res.json(response);
  } catch (err) {
    next(err);
  }
});

router.get("/dishes/:id", async (req, res, next) => {
  try {
    const db = getDb();
    const collection = db.collection("dishes");
    if (!ObjectId.isValid(req.params.id)) {
      return res.status(400).json({ error: "Invalid dish id" });
    }
    const dish = await collection.findOne({ _id: new ObjectId(req.params.id) });

    if (!dish) {
      return res.status(404).json({ error: "Dish not found" });
    }

    res.json(mapDish(dish));
  } catch (err) {
    next(err);
  }
});

module.exports = router;
