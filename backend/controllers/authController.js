const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const { getCollection } = require("../config/db");
const { signAuthToken, sanitizeUser } = require("../middleware/authMiddleware");

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
const NAME_REGEX = /^[A-Za-z][A-Za-z\s'.-]{1,59}$/;
const BCRYPT_SALT_ROUNDS = 10;

function validatePasswordStrength(password) {
  if (!password || typeof password !== "string") {
    return "Password is required.";
  }
  if (/\s/.test(password)) {
    return "Password cannot contain spaces.";
  }
  if (password.length < 8) {
    return "Password must be at least 8 characters long.";
  }
  if (!/[A-Za-z]/.test(password) || !/[0-9]/.test(password)) {
    return "Password must include at least one letter and one number.";
  }
  return null;
}

// POST /api/v1/auth/register
exports.register = async (req, res) => {
  try {
    const {
      name,
      email,
      password,
      age,
      weightKg,
      heightCm,
      gender,
      fitnessGoal,
      activityLevel
    } = req.body;

    if (!name || typeof name !== "string" || !NAME_REGEX.test(name.trim())) {
      return res.status(400).json({
        success: false,
        message: "Full name must be at least 2 letters and contain only valid name characters."
      });
    }

    if (!email || typeof email !== "string" || !EMAIL_REGEX.test(email.trim())) {
      return res.status(400).json({
        success: false,
        message: "Please provide a valid email address."
      });
    }

    const passwordError = validatePasswordStrength(password);
    if (passwordError) {
      return res.status(400).json({ success: false, message: passwordError });
    }

    const normalizedEmail = email.toLowerCase().trim();
    const usersCol = getCollection("users");
    const existing = await usersCol.findOne({ email: normalizedEmail });
    if (existing) {
      return res.status(409).json({
        success: false,
        message: "An account with this email already exists."
      });
    }

    const passwordHash = await bcrypt.hash(password, BCRYPT_SALT_ROUNDS);
    const userId = "user_" + Date.now();
    const now = new Date();

    const hasAge = age !== undefined && age !== null && age !== "" && Number(age) > 0;
    const hasWeight = weightKg !== undefined && weightKg !== null && weightKg !== "" && Number(weightKg) > 0;
    const hasHeight = heightCm !== undefined && heightCm !== null && heightCm !== "" && Number(heightCm) > 0;

    const newUser = {
      userId,
      name: name.trim(),
      email: normalizedEmail,
      passwordHash,
      age: hasAge ? Number(age) : null,
      gender: gender || null,
      weightKg: hasWeight ? Number(weightKg) : null,
      heightCm: hasHeight ? Number(heightCm) : null,
      fitnessGoal: fitnessGoal || null,
      activityLevel: activityLevel || null,
      dailyCalorieTarget: null,
      dailyProteinTarget: null,
      profileCompleted: hasAge && hasWeight && hasHeight,
      joinedDate: now,
      createdAt: now,
      updatedAt: now
    };

    await usersCol.insertOne(newUser);

    const token = signAuthToken(newUser);
    res.status(201).json({
      success: true,
      message: "Account created successfully. Welcome to LiftLog!",
      data: {
        token,
        user: sanitizeUser(newUser)
      }
    });
  } catch (error) {
    if (error.code === 11000) {
      return res.status(409).json({
        success: false,
        message: "An account with this email already exists."
      });
    }
    console.error("Register error:", error);
    res.status(500).json({
      success: false,
      message: "Unable to complete registration. Please try again."
    });
  }
};

// POST /api/v1/auth/login
exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: "Email and password are required."
      });
    }

    const normalizedEmail = String(email).toLowerCase().trim();
    const usersCol = getCollection("users");
    const user = await usersCol.findOne({ email: normalizedEmail });

    if (!user || !user.passwordHash) {
      return res.status(401).json({
        success: false,
        message: "Invalid email or password."
      });
    }

    const isMatch = await bcrypt.compare(String(password), user.passwordHash);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: "Invalid email or password."
      });
    }

    const token = signAuthToken(user);
    res.json({
      success: true,
      message: `Welcome back, ${user.name}!`,
      data: {
        token,
        user: sanitizeUser(user)
      }
    });
  } catch (error) {
    console.error("Login error:", error);
    res.status(500).json({
      success: false,
      message: "Unable to sign in right now. Please try again."
    });
  }
};

// POST /api/v1/auth/logout
exports.logout = async (req, res) => {
  try {
    const token = req.token;
    const decoded = jwt.decode(token);
    const expiresAt = decoded && decoded.exp
      ? new Date(decoded.exp * 1000)
      : new Date(Date.now() + 7 * 24 * 60 * 60 * 1000);

    await getCollection("revoked_tokens").updateOne(
      { token },
      {
        $set: {
          token,
          userId: req.user.userId,
          revokedAt: new Date(),
          expiresAt
        }
      },
      { upsert: true }
    );

    res.json({
      success: true,
      message: "Logged out successfully."
    });
  } catch (error) {
    console.error("Logout error:", error);
    res.status(500).json({
      success: false,
      message: "Unable to log out cleanly."
    });
  }
};

// GET /api/v1/auth/me
exports.getMe = async (req, res) => {
  try {
    const user = await getCollection("users").findOne({ userId: req.user.userId });
    if (!user) {
      return res.status(404).json({
        success: false,
        message: "User account not found."
      });
    }
    res.json({
      success: true,
      data: sanitizeUser(user)
    });
  } catch (error) {
    console.error("GetMe error:", error);
    res.status(500).json({
      success: false,
      message: "Unable to load account profile."
    });
  }
};

// PUT /api/v1/auth/change-password
exports.changePassword = async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;
    if (!currentPassword || !newPassword) {
      return res.status(400).json({
        success: false,
        message: "Current password and new password are required."
      });
    }

    const strengthError = validatePasswordStrength(newPassword);
    if (strengthError) {
      return res.status(400).json({ success: false, message: strengthError });
    }

    const usersCol = getCollection("users");
    const user = await usersCol.findOne({ userId: req.user.userId });
    if (!user || !user.passwordHash) {
      return res.status(404).json({ success: false, message: "User not found." });
    }

    const isMatch = await bcrypt.compare(String(currentPassword), user.passwordHash);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: "Current password is incorrect."
      });
    }

    const newHash = await bcrypt.hash(String(newPassword), BCRYPT_SALT_ROUNDS);
    await usersCol.updateOne(
      { userId: req.user.userId },
      {
        $set: { passwordHash: newHash, updatedAt: new Date() },
        $unset: { password: "" }
      }
    );

    res.json({
      success: true,
      message: "Password updated successfully."
    });
  } catch (error) {
    console.error("Change password error:", error);
    res.status(500).json({
      success: false,
      message: "Unable to update password."
    });
  }
};
