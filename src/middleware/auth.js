const jwt = require("jsonwebtoken");

// Middleware untuk verifikasi JWT token
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers["authorization"];
  const token = authHeader && authHeader.split(" ")[1]; // Bearer TOKEN

  if (!token) {
    return res.status(401).json({
      message: "Access token diperlukan",
      error: "Token tidak ditemukan",
    });
  }

  jwt.verify(token, process.env.JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({
        message: "Token tidak valid atau sudah kedaluwarsa",
        error: err.message,
      });
    }

    req.user = user; // Menyimpan user info ke request
    next();
  });
};

module.exports = { authenticateToken };




