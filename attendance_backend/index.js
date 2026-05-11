const express = require("express");
const cors = require("cors");

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

let users = [];
let attendances = [];

app.get("/", (req, res) => {
  res.json({ message: "Backend is running 🚀" });
});

app.post("/signup", (req, res) => {
  const { id, name, gender, role } = req.body;
  console.log("BODY:", req.body);
  if (!id || !name || !gender || !role) {
    return res.status(400).json({
      success: false,
      message: "Data tidak lengkap",
    });
  }

  const user = { id, name, gender, role };
  users.push(user);

  res.status(201).json({
    success: true,
    user,
  });
});

app.get("/user", (req, res) => {
  if (users.length === 0) {
    return res.status(404).json({
      success: false,
      message: "Belum ada user",
    });
  }

  res.json({
    success: true,
    user: users[users.length - 1],
  });
});

app.post("/attendance", (req, res) => {
  console.log("🔥 ATTENDANCE HIT");
  console.log("BODY:", req.body);

  const { id, location, latitude, longitude, time } = req.body;

  if (!id || !location) {
    return res.status(400).json({
      success: false,
      message: "Data absensi tidak lengkap",
    });
  }

  const attendance = {
    id,
    location,
    latitude,
    longitude,
    time: time || new Date().toISOString(),
  };

  attendances.push(attendance);

  res.status(201).json({
    success: true,
    attendance,
  });
});

app.get("/attendance", (req, res) => {
  res.json({
    success: true,
    total: attendances.length,
    data: attendances,
  });
});

app.get("/attendance/:id", (req, res) => {
  const { id } = req.params;

  const data = attendances.filter((a) => a.id === id);

  res.json({
    success: true,
    total: data.length,
    data,
  });
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`Server running at http://localhost:${PORT}`);
});
