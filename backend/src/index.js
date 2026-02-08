require("dotenv").config();
const express = require("express");
const cors = require("cors");
const { errorHandler } = require("./middleware/errorHandler");
const { connect } = require("./db/mongo");

const regionsRoutes = require("./routes/regions");
const countriesRoutes = require("./routes/countries");
const cuisinesRoutes = require("./routes/cuisines");
const dishesRoutes = require("./routes/dishes");
const searchRoutes = require("./routes/search");
const filtersRoutes = require("./routes/filters");
const authRoutes = require("./routes/auth");

const app = express();

app.use(cors());
app.use(express.json());

app.get("/health", (req, res) => {
  res.json({ status: "ok" });
});

app.use(regionsRoutes);
app.use(countriesRoutes);
app.use(cuisinesRoutes);
app.use(dishesRoutes);
app.use(searchRoutes);
app.use(filtersRoutes);
app.use(authRoutes);

app.use(errorHandler);

const port = process.env.PORT || 4000;

async function start() {
  await connect();
  app.listen(port, () => {
    console.log(`CookBuddy API running on port ${port}`);
  });
}

start().catch((err) => {
  console.error("Failed to start server", err);
  process.exit(1);
});
