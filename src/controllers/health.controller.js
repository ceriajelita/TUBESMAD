const pool = require("../config/db");

// CREATE DATA KESEHATAN
exports.createRecord = async (req, res) => {
  try {
    const userId = req.user.id; // Get from authenticated user
    const {
      blood_pressure_systolic,
      blood_pressure_diastolic,
      blood_sugar,
      weight,
      height,
      mood,
      notes,
    } = req.body;

    const result = await pool.query(
      `INSERT INTO health_records 
      (user_id, blood_pressure_systolic, blood_pressure_diastolic, blood_sugar, weight, height, mood, notes)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
      RETURNING *`,
      [
        userId,
        blood_pressure_systolic,
        blood_pressure_diastolic,
        blood_sugar,
        weight,
        height || null,
        mood,
        notes || null,
      ]
    );

    res.status(201).json({
      message: "Data kesehatan berhasil disimpan",
      data: result.rows[0],
    });
  } catch (error) {
    res.status(500).json({
      message: "Gagal menyimpan data kesehatan",
      error: error.message,
    });
  }
};

// GET ALL RECORDS BY USER (dari user yang login)
exports.getMyRecords = async (req, res) => {
  try {
    const userId = req.user.id;

    const result = await pool.query(
      `SELECT * FROM health_records 
       WHERE user_id = $1 
       ORDER BY created_at DESC`,
      [userId]
    );

    res.json({
      message: "Data kesehatan berhasil diambil",
      data: result.rows,
    });
  } catch (error) {
    res.status(500).json({
      message: "Gagal mengambil data kesehatan",
      error: error.message,
    });
  }
};

// GET RECORD BY ID
exports.getRecordById = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const result = await pool.query(
      `SELECT * FROM health_records 
       WHERE id = $1 AND user_id = $2`,
      [id, userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        message: "Data kesehatan tidak ditemukan",
      });
    }

    res.json({
      message: "Data kesehatan berhasil diambil",
      data: result.rows[0],
    });
  } catch (error) {
    res.status(500).json({
      message: "Gagal mengambil data kesehatan",
      error: error.message,
    });
  }
};

// GET CHART DATA (untuk grafik progres)
exports.getChartData = async (req, res) => {
  try {
    const userId = req.user.id;
    const { type, days = 30 } = req.query; // type: blood_pressure, blood_sugar, weight, mood
    const daysInt = parseInt(days);

    let query;
    switch (type) {
      case "blood_pressure":
        query = `SELECT 
          created_at,
          blood_pressure_systolic,
          blood_pressure_diastolic
          FROM health_records 
          WHERE user_id = $1 
            AND created_at >= NOW() - INTERVAL '${daysInt} days'
            AND blood_pressure_systolic IS NOT NULL
          ORDER BY created_at ASC`;
        break;
      case "blood_sugar":
        query = `SELECT 
          created_at,
          blood_sugar
          FROM health_records 
          WHERE user_id = $1 
            AND blood_sugar IS NOT NULL 
            AND created_at >= NOW() - INTERVAL '${daysInt} days'
          ORDER BY created_at ASC`;
        break;
      case "weight":
        query = `SELECT 
          created_at,
          weight
          FROM health_records 
          WHERE user_id = $1 
            AND weight IS NOT NULL 
            AND created_at >= NOW() - INTERVAL '${daysInt} days'
          ORDER BY created_at ASC`;
        break;
      case "mood":
        query = `SELECT 
          created_at::date as date,
          mood,
          COUNT(*) as count
          FROM health_records 
          WHERE user_id = $1 
            AND mood IS NOT NULL 
            AND created_at >= NOW() - INTERVAL '${daysInt} days'
          GROUP BY created_at::date, mood
          ORDER BY date ASC`;
        break;
      default:
        // Return all data types
        query = `SELECT 
          created_at,
          blood_pressure_systolic,
          blood_pressure_diastolic,
          blood_sugar,
          weight,
          mood
          FROM health_records 
          WHERE user_id = $1 
            AND created_at >= NOW() - INTERVAL '${daysInt} days'
          ORDER BY created_at ASC`;
    }

    const result = await pool.query(query, [userId]);

    res.json({
      message: "Data chart berhasil diambil",
      data: result.rows,
    });
  } catch (error) {
    res.status(500).json({
      message: "Gagal mengambil data chart",
      error: error.message,
    });
  }
};

// UPDATE RECORD
exports.updateRecord = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;
    const {
      blood_pressure_systolic,
      blood_pressure_diastolic,
      blood_sugar,
      weight,
      height,
      mood,
      notes,
    } = req.body;

    // Cek apakah record milik user
    const checkResult = await pool.query(
      "SELECT id FROM health_records WHERE id = $1 AND user_id = $2",
      [id, userId]
    );

    if (checkResult.rows.length === 0) {
      return res.status(404).json({
        message: "Data kesehatan tidak ditemukan",
      });
    }

    const result = await pool.query(
      `UPDATE health_records 
       SET blood_pressure_systolic = $1,
           blood_pressure_diastolic = $2,
           blood_sugar = $3,
           weight = $4,
           height = $5,
           mood = $6,
           notes = $7
       WHERE id = $8 AND user_id = $9
       RETURNING *`,
      [
        blood_pressure_systolic,
        blood_pressure_diastolic,
        blood_sugar,
        weight,
        height || null,
        mood,
        notes || null,
        id,
        userId,
      ]
    );

    res.json({
      message: "Data kesehatan berhasil diupdate",
      data: result.rows[0],
    });
  } catch (error) {
    res.status(500).json({
      message: "Gagal mengupdate data kesehatan",
      error: error.message,
    });
  }
};

// DELETE RECORD
exports.deleteRecord = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    // Cek apakah record milik user
    const checkResult = await pool.query(
      "SELECT id FROM health_records WHERE id = $1 AND user_id = $2",
      [id, userId]
    );

    if (checkResult.rows.length === 0) {
      return res.status(404).json({
        message: "Data kesehatan tidak ditemukan",
      });
    }

    await pool.query("DELETE FROM health_records WHERE id = $1 AND user_id = $2", [
      id,
      userId,
    ]);

    res.json({
      message: "Data kesehatan berhasil dihapus",
    });
  } catch (error) {
    res.status(500).json({
      message: "Gagal menghapus data kesehatan",
      error: error.message,
    });
  }
};
