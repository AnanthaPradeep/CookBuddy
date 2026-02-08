const express = require("express");
const bcrypt = require("bcryptjs");
const crypto = require("crypto");
const jwt = require("jsonwebtoken");
const { z } = require("zod");
const { getDb } = require("../db/mongo");
const { auth } = require("../middleware/auth");

const router = express.Router();

const signupSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
  name: z.string().min(2).optional(),
  country: z.string().optional(),
});

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
});

const forgotSchema = z.object({
  email: z.string().email(),
});

const resetSchema = z.object({
  token: z.string().min(10),
  password: z.string().min(8),
});

const updateMeSchema = z.object({
  name: z.string().min(2).optional(),
  country: z.string().optional(),
});

function createToken(user) {
  return jwt.sign(
    { id: user._id.toString(), email: user.email },
    process.env.JWT_SECRET,
    { expiresIn: "30d" }
  );
}

function createRefreshToken() {
  return crypto.randomBytes(32).toString("hex");
}

function createOtp() {
  return Math.floor(100000 + Math.random() * 900000).toString();
}

router.post("/auth/signup", async (req, res, next) => {
  try {
    const parsed = signupSchema.safeParse(req.body);
    if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

    const { email, password, name, country } = parsed.data;
    const db = getDb();
    const users = db.collection("users");

    const existing = await users.findOne({ email });
    if (existing) return res.status(409).json({ error: "Email already used" });

    const passwordHash = await bcrypt.hash(password, 10);
    const otpCode = createOtp();
    const otpExp = Date.now() + 1000 * 60 * 10;
    const refreshToken = createRefreshToken();
    const refreshTokenHash = await bcrypt.hash(refreshToken, 10);
    const userDoc = {
      email,
      passwordHash,
      name: name || "",
      country: country || process.env.DEFAULT_COUNTRY || "India",
      emailVerified: false,
      otpCode,
      otpExp,
      refreshTokenHash,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };

    const result = await users.insertOne(userDoc);
    const user = { _id: result.insertedId, email, name: userDoc.name, country: userDoc.country };
    const token = createToken(user);
    res.json({
      token,
      refreshToken,
      otpCode,
      user: {
        id: user._id.toString(),
        email: user.email,
        name: user.name,
        country: user.country,
      },
    });
  } catch (err) {
    next(err);
  }
});

router.post("/auth/send-otp", async (req, res, next) => {
  try {
    const parsed = forgotSchema.safeParse(req.body);
    if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

    const { email } = parsed.data;
    const db = getDb();
    const users = db.collection("users");
    const user = await users.findOne({ email });
    if (!user) return res.json({ ok: true });

    const otpCode = createOtp();
    const otpExp = Date.now() + 1000 * 60 * 10;
    await users.updateOne(
      { _id: user._id },
      { $set: { otpCode, otpExp, updatedAt: new Date().toISOString() } }
    );

    res.json({ ok: true, otpCode });
  } catch (err) {
    next(err);
  }
});

router.post("/auth/verify-otp", async (req, res, next) => {
  try {
    const parsed = z
      .object({ email: z.string().email(), code: z.string().min(4) })
      .safeParse(req.body);
    if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

    const { email, code } = parsed.data;
    const db = getDb();
    const users = db.collection("users");

    const user = await users.findOne({ email });
    if (!user || user.otpCode !== code || user.otpExp < Date.now()) {
      return res.status(400).json({ error: "Invalid or expired OTP" });
    }

    const refreshToken = createRefreshToken();
    const refreshTokenHash = await bcrypt.hash(refreshToken, 10);

    await users.updateOne(
      { _id: user._id },
      {
        $set: {
          emailVerified: true,
          refreshTokenHash,
          updatedAt: new Date().toISOString(),
        },
        $unset: { otpCode: "", otpExp: "" },
      }
    );

    const token = createToken(user);
    res.json({
      token,
      refreshToken,
      user: {
        id: user._id.toString(),
        email: user.email,
        name: user.name || "",
        country: user.country || "",
      },
    });
  } catch (err) {
    next(err);
  }
});

router.post("/auth/login", async (req, res, next) => {
  try {
    const parsed = loginSchema.safeParse(req.body);
    if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

    const { email, password } = parsed.data;
    const db = getDb();
    const users = db.collection("users");

    const user = await users.findOne({ email });
    if (!user) return res.status(401).json({ error: "Invalid credentials" });

    const ok = await bcrypt.compare(password, user.passwordHash);
    if (!ok) return res.status(401).json({ error: "Invalid credentials" });

    if (!user.emailVerified) {
      return res.status(403).json({ error: "Email not verified" });
    }

    const refreshToken = createRefreshToken();
    const refreshTokenHash = await bcrypt.hash(refreshToken, 10);
    await users.updateOne(
      { _id: user._id },
      { $set: { refreshTokenHash, updatedAt: new Date().toISOString() } }
    );

    const token = createToken(user);
    res.json({
      token,
      refreshToken,
      user: {
        id: user._id.toString(),
        email: user.email,
        name: user.name || "",
        country: user.country || "",
      },
    });
  } catch (err) {
    next(err);
  }
});

router.post("/auth/refresh", async (req, res, next) => {
  try {
    const parsed = z
      .object({ email: z.string().email(), refreshToken: z.string().min(10) })
      .safeParse(req.body);
    if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

    const { email, refreshToken } = parsed.data;
    const db = getDb();
    const users = db.collection("users");
    const user = await users.findOne({ email });
    if (!user) return res.status(401).json({ error: "Invalid token" });

    const ok = await bcrypt.compare(refreshToken, user.refreshTokenHash);
    if (!ok) return res.status(401).json({ error: "Invalid token" });

    const token = createToken(user);
    const newRefresh = createRefreshToken();
    const refreshTokenHash = await bcrypt.hash(newRefresh, 10);
    await users.updateOne(
      { _id: user._id },
      { $set: { refreshTokenHash, updatedAt: new Date().toISOString() } }
    );

    res.json({
      token,
      refreshToken: newRefresh,
      user: {
        id: user._id.toString(),
        email: user.email,
        name: user.name || "",
        country: user.country || "",
      },
    });
  } catch (err) {
    next(err);
  }
});

router.post("/auth/forgot-password", async (req, res, next) => {
  try {
    const parsed = forgotSchema.safeParse(req.body);
    if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

    const { email } = parsed.data;
    const db = getDb();
    const users = db.collection("users");

    const user = await users.findOne({ email });
    if (!user) return res.json({ ok: true });

    const resetToken = crypto.randomBytes(24).toString("hex");
    const resetTokenExp = Date.now() + 1000 * 60 * 30;

    await users.updateOne(
      { _id: user._id },
      { $set: { resetToken, resetTokenExp, updatedAt: new Date().toISOString() } }
    );

    res.json({ ok: true, resetToken });
  } catch (err) {
    next(err);
  }
});

router.post("/auth/reset-password", async (req, res, next) => {
  try {
    const parsed = resetSchema.safeParse(req.body);
    if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

    const { token, password } = parsed.data;
    const db = getDb();
    const users = db.collection("users");

    const user = await users.findOne({ resetToken: token, resetTokenExp: { $gt: Date.now() } });
    if (!user) return res.status(400).json({ error: "Invalid or expired token" });

    const passwordHash = await bcrypt.hash(password, 10);
    await users.updateOne(
      { _id: user._id },
      {
        $set: { passwordHash, updatedAt: new Date().toISOString() },
        $unset: { resetToken: "", resetTokenExp: "" },
      }
    );

    res.json({ ok: true });
  } catch (err) {
    next(err);
  }
});

router.get("/me", auth, async (req, res, next) => {
  try {
    const db = getDb();
    const users = db.collection("users");
    const user = await users.findOne({ _id: new (require("mongodb").ObjectId)(req.user.id) });
    if (!user) return res.status(404).json({ error: "User not found" });

    res.json({
      id: user._id.toString(),
      email: user.email,
      name: user.name || "",
      country: user.country || "",
    });
  } catch (err) {
    next(err);
  }
});

router.patch("/me", auth, async (req, res, next) => {
  try {
    const parsed = updateMeSchema.safeParse(req.body);
    if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

    const db = getDb();
    const users = db.collection("users");
    await users.updateOne(
      { _id: new (require("mongodb").ObjectId)(req.user.id) },
      { $set: { ...parsed.data, updatedAt: new Date().toISOString() } }
    );

    const user = await users.findOne({ _id: new (require("mongodb").ObjectId)(req.user.id) });
    res.json({
      id: user._id.toString(),
      email: user.email,
      name: user.name || "",
      country: user.country || "",
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
