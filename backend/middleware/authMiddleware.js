const jwt = require("jsonwebtoken");
const rateLimit = require("express-rate-limit");
const { getCollection } = require("../config/db");

const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET) {
  throw new Error("JWT_SECRET environment variable is required.");
}

const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || "7d";

/**
 * Strip sensitive credential fields before sending any user object to clients.
 */
function sanitizeUser(user) {
  if (!user) return null;
  const { password, passwordHash, _id, ...safeUser } = user;
  return safeUser;
}

/**
 * Generate a signed JWT for an authenticated user.
 */
function signAuthToken(user) {
  return jwt.sign(
    {
      userId: user.userId,
      email: user.email,
      name: user.name
    },
    JWT_SECRET,
    { expiresIn: JWT_EXPIRES_IN }
  );
}

/**
 * Extract bearer token from Authorization header.
 */
function extractBearerToken(req) {
  const authHeader = req.headers.authorization || "";
  if (authHeader.startsWith("Bearer ")) {
    return authHeader.slice(7).trim();
  }
  return null;
}

/**
 * Middleware: Require a valid, non-revoked JWT token.
 * Attaches req.user = { userId, email, name } and req.token.
 */
async function requireAuth(req, res, next) {
  try {
    const token = extractBearerToken(req);
    if (!token) {
      return res.status(401).json({
        success: false,
        message: "Authentication required. Please sign in."
      });
    }

    let decoded;
    try {
      decoded = jwt.verify(token, JWT_SECRET);
    } catch (err) {
      return res.status(401).json({
        success: false,
        message: "Session expired or invalid token. Please sign in again."
      });
    }

    // Check token revocation list (populated on logout)
    const revoked = await getCollection("revoked_tokens").findOne({ token });
    if (revoked) {
      return res.status(401).json({
        success: false,
        message: "Session has been logged out. Please sign in again."
      });
    }

    req.user = {
      userId: decoded.userId,
      email: decoded.email,
      name: decoded.name
    };
    req.token = token;
    next();
  } catch (error) {
    console.error("Auth middleware error:", error);
    return res.status(500).json({
      success: false,
      message: "Authentication verification failed."
    });
  }
}

/**
 * Rate limiter for login & registration endpoints to prevent brute-force attacks.
 */
const authRateLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 25, // max 25 attempts per IP per window
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    message: "Too many authentication attempts. Please try again in 15 minutes."
  }
});

module.exports = {
  requireAuth,
  authRateLimiter,
  signAuthToken,
  sanitizeUser,
  extractBearerToken
};
