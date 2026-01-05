const express = require("express");
const cors = require("cors");
const userRoutes = require("./routes/user.routes");
const healthRoutes = require("./routes/health.routes");
const adviceRoutes = require("./routes/advice.routes");
require("dotenv").config();

const app = express();

app.use(cors());
app.use(express.json());
app.use("/api/users", userRoutes);
app.use("/api/health", healthRoutes);
app.use("/api/advice", adviceRoutes);

app.get("/", (req, res) => {
  res.send("HealthTrack API is running");
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
