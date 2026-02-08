const express = require("express");
const { getDb } = require("../db/mongo");

const router = express.Router();

router.get("/filters", async (req, res, next) => {
  try {
    const db = getDb();
    const [regions, countries, cuisines, difficulties] = await Promise.all([
      db.collection("dishes").distinct("region"),
      db.collection("dishes").distinct("country"),
      db.collection("dishes").distinct("cuisine"),
      db.collection("dishes").distinct("difficulty"),
    ]);

    res.json({
      regions: regions.filter(Boolean).sort(),
      countries: countries.filter(Boolean).sort(),
      cuisines: cuisines.filter(Boolean).sort(),
      difficulties: difficulties.filter(Boolean).sort(),
      vegOptions: [true, false],
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
