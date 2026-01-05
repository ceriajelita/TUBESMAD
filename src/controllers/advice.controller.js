const pool = require("../config/db");

// GET HEALTH ADVICE berdasarkan data kesehatan terakhir
exports.getHealthAdvice = async (req, res) => {
  try {
    const userId = req.user.id;

    // Ambil data kesehatan terakhir
    const latestRecord = await pool.query(
      `SELECT * FROM health_records 
       WHERE user_id = $1 
       ORDER BY created_at DESC 
       LIMIT 1`,
      [userId]
    );

    if (latestRecord.rows.length === 0) {
      return res.json({
        message: "Belum ada data kesehatan. Silakan input data terlebih dahulu.",
        advice: [],
      });
    }

    const record = latestRecord.rows[0];
    const advice = [];

    // Analisis Tekanan Darah
    if (record.blood_pressure_systolic && record.blood_pressure_diastolic) {
      const systolic = record.blood_pressure_systolic;
      const diastolic = record.blood_pressure_diastolic;

      if (systolic < 90 || diastolic < 60) {
        advice.push({
          type: "blood_pressure",
          level: "low",
          message: "Tekanan darah Anda rendah (hipotensi).",
          recommendations: [
            "Perbanyak konsumsi air putih",
            "Tingkatkan asupan garam (dalam batas wajar)",
            "Hindari berdiri terlalu cepat",
            "Konsultasi dengan dokter jika gejala berlanjut",
          ],
        });
      } else if (systolic >= 140 || diastolic >= 90) {
        advice.push({
          type: "blood_pressure",
          level: "high",
          message: "Tekanan darah Anda tinggi (hipertensi).",
          recommendations: [
            "Kurangi konsumsi garam",
            "Olahraga rutin 30 menit per hari",
            "Kurangi stres dan istirahat yang cukup",
            "Hindari merokok dan alkohol",
            "Konsultasi dengan dokter untuk pengobatan",
          ],
        });
      } else if (systolic >= 120 || diastolic >= 80) {
        advice.push({
          type: "blood_pressure",
          level: "pre_high",
          message: "Tekanan darah Anda mendekati tinggi (pre-hipertensi).",
          recommendations: [
            "Mulai kurangi konsumsi garam",
            "Olahraga rutin minimal 3x seminggu",
            "Kontrol berat badan",
            "Monitor tekanan darah secara berkala",
          ],
        });
      } else {
        advice.push({
          type: "blood_pressure",
          level: "normal",
          message: "Tekanan darah Anda dalam rentang normal.",
          recommendations: [
            "Pertahankan pola makan sehat",
            "Tetap berolahraga rutin",
            "Monitor tekanan darah secara berkala",
          ],
        });
      }
    }

    // Analisis Gula Darah
    if (record.blood_sugar) {
      const bloodSugar = record.blood_sugar;

      if (bloodSugar < 70) {
        advice.push({
          type: "blood_sugar",
          level: "low",
          message: "Gula darah Anda rendah (hipoglikemia).",
          recommendations: [
            "Konsumsi makanan/minuman manis segera",
            "Makan makanan kecil secara teratur",
            "Monitor gula darah secara rutin",
            "Konsultasi dengan dokter jika sering terjadi",
          ],
        });
      } else if (bloodSugar > 200) {
        advice.push({
          type: "blood_sugar",
          level: "high",
          message: "Gula darah Anda tinggi (hiperglikemia).",
          recommendations: [
            "Kurangi konsumsi makanan tinggi gula",
            "Olahraga rutin untuk membantu menurunkan gula darah",
            "Konsumsi makanan dengan indeks glikemik rendah",
            "Konsultasi dengan dokter untuk pengobatan",
          ],
        });
      } else if (bloodSugar > 140) {
        advice.push({
          type: "blood_sugar",
          level: "pre_high",
          message: "Gula darah Anda sedikit tinggi.",
          recommendations: [
            "Kurangi konsumsi makanan manis",
            "Tingkatkan aktivitas fisik",
            "Konsumsi makanan berserat tinggi",
            "Monitor gula darah secara rutin",
          ],
        });
      } else {
        advice.push({
          type: "blood_sugar",
          level: "normal",
          message: "Gula darah Anda dalam rentang normal.",
          recommendations: [
            "Pertahankan pola makan seimbang",
            "Tetap berolahraga rutin",
            "Monitor gula darah secara berkala",
          ],
        });
      }
    }

    // Analisis Berat Badan dengan saran spesifik berdasarkan BMI
    if (record.weight) {
      const weight = parseFloat(record.weight);
      const height = record.height ? parseFloat(record.height) : null;
      let weightAdvice;
      let bmi = null;
      let bmiCategory = '';

      // Hitung BMI jika tinggi badan tersedia
      if (height && height > 0) {
        const heightInMeters = height / 100; // Convert cm to meters
        bmi = weight / (heightInMeters * heightInMeters);
        
        if (bmi < 18.5) {
          bmiCategory = 'Underweight (Kurus)';
        } else if (bmi >= 18.5 && bmi < 25) {
          bmiCategory = 'Normal (Ideal)';
        } else if (bmi >= 25 && bmi < 30) {
          bmiCategory = 'Overweight (Berlebih)';
        } else {
          bmiCategory = 'Obese (Obesitas)';
        }
      }

      // Gunakan BMI jika tersedia, jika tidak gunakan berat badan saja
      if (bmi !== null) {
        if (bmi < 18.5) {
          // Underweight
          weightAdvice = {
            type: "weight",
            level: "warning",
            message: `BMI Anda ${bmi.toFixed(1)} (${bmiCategory}). Berat badan ${weight} kg dengan tinggi ${height} cm tergolong kurus.`,
            recommendations: [
              "Konsultasi dengan dokter atau ahli gizi untuk evaluasi kesehatan menyeluruh",
              "Tingkatkan asupan kalori harian secara bertahap (tambah 300-500 kalori per hari)",
              "Konsumsi makanan tinggi protein (daging tanpa lemak, ikan, telur, kacang-kacangan, susu)",
              "Tambahkan camilan sehat di antara waktu makan (kacang, buah, yogurt)",
              "Lakukan olahraga ringan untuk membangun massa otot (strength training 2-3x seminggu)",
              "Makan 5-6 kali sehari dalam porsi kecil untuk meningkatkan nafsu makan",
              "Hindari makanan cepat saji, pilih makanan bergizi dan padat kalori",
              "Monitor berat badan setiap minggu untuk melihat progres",
            ],
          };
        } else if (bmi >= 18.5 && bmi < 25) {
          // Normal
          weightAdvice = {
            type: "weight",
            level: "normal",
            message: `BMI Anda ${bmi.toFixed(1)} (${bmiCategory}). Berat badan ${weight} kg dengan tinggi ${height} cm dalam rentang ideal.`,
            recommendations: [
              "Pertahankan pola makan seimbang dan teratur (3x makan utama + 2x snack)",
              "Olahraga rutin 3-4 kali seminggu (kombinasi kardio dan strength training)",
              "Timbang berat badan pada waktu yang sama setiap hari untuk monitoring",
              "Konsumsi makanan bergizi seimbang: sayuran, buah, protein, karbohidrat kompleks",
              "Minum air putih minimal 8 gelas per hari untuk menjaga metabolisme",
              "Hindari makanan olahan, tinggi gula, dan tinggi lemak jenuh",
              "Istirahat yang cukup (7-9 jam per hari) untuk menjaga kesehatan",
            ],
          };
        } else if (bmi >= 25 && bmi < 30) {
          // Overweight
          weightAdvice = {
            type: "weight",
            level: "pre_high",
            message: `BMI Anda ${bmi.toFixed(1)} (${bmiCategory}). Berat badan ${weight} kg dengan tinggi ${height} cm tergolong berlebih.`,
            recommendations: [
              "Kurangi asupan kalori harian secara bertahap (deficit 300-500 kalori per hari)",
              "Tingkatkan aktivitas fisik: olahraga 4-5 kali seminggu minimal 30 menit",
              "Kurangi konsumsi karbohidrat sederhana (nasi putih, roti putih, gula) dan gula",
              "Perbanyak konsumsi sayuran (minimal 5 porsi per hari) dan protein tanpa lemak",
              "Kontrol porsi makan menggunakan piring kecil dan hindari makan berlebihan",
              "Konsultasi dengan ahli gizi untuk program diet yang sehat dan berkelanjutan",
              "Minum air putih sebelum makan untuk mengurangi nafsu makan",
              "Hindari makan malam setelah jam 8 malam",
            ],
          };
        } else {
          // Obese
          weightAdvice = {
            type: "weight",
            level: "high",
            message: `BMI Anda ${bmi.toFixed(1)} (${bmiCategory}). Berat badan ${weight} kg dengan tinggi ${height} cm tergolong obesitas.`,
            recommendations: [
              "Konsultasi segera dengan dokter untuk evaluasi kesehatan menyeluruh (tekanan darah, gula darah, kolesterol)",
              "Mulai program penurunan berat badan dengan ahli gizi yang berpengalaman",
              "Kurangi asupan kalori secara signifikan (deficit 500-750 kalori per hari)",
              "Olahraga rutin: kombinasi kardio (jalan cepat, bersepeda) dan strength training",
              "Hindari makanan cepat saji, minuman manis, dan makanan olahan tinggi kalori",
              "Perbanyak konsumsi serat (sayuran, buah, biji-bijian) untuk rasa kenyang lebih lama",
              "Makan dalam porsi kecil dan lebih sering (5-6 kali sehari) untuk menjaga metabolisme",
              "Monitor berat badan dan lingkar pinggang setiap minggu",
              "Cari dukungan dari keluarga atau bergabung dengan komunitas penurunan berat badan",
            ],
          };
        }
      } else {
        // Fallback: gunakan berat badan saja jika tinggi badan tidak tersedia
        // (menggunakan logika sebelumnya sebagai fallback)
        if (weight < 45) {
          weightAdvice = {
            type: "weight",
            level: "warning",
            message: `Berat badan Anda ${weight} kg tergolong sangat kurus. (Catatan: Untuk analisis lebih akurat, mohon tambahkan tinggi badan)`,
            recommendations: [
              "Konsultasi dengan dokter atau ahli gizi untuk evaluasi kesehatan",
              "Tingkatkan asupan kalori dengan makanan bergizi seimbang",
              "Konsumsi makanan tinggi protein (daging, ikan, telur, kacang-kacangan)",
              "Tambahkan camilan sehat di antara waktu makan",
              "Lakukan olahraga ringan untuk membangun massa otot",
              "Hindari makanan cepat saji, pilih makanan bergizi",
            ],
          };
        } else if (weight >= 45 && weight < 50) {
          weightAdvice = {
            type: "weight",
            level: "low",
            message: `Berat badan Anda ${weight} kg tergolong kurus. (Catatan: Untuk analisis lebih akurat, mohon tambahkan tinggi badan)`,
            recommendations: [
              "Tingkatkan asupan kalori harian secara bertahap",
              "Konsumsi makanan padat nutrisi (alpukat, kacang, biji-bijian)",
              "Tambahkan protein dalam setiap makanan",
              "Olahraga ringan untuk membangun otot, bukan hanya kardio",
              "Makan 5-6 kali sehari dalam porsi kecil",
              "Konsultasi dengan ahli gizi untuk rencana diet yang tepat",
            ],
          };
        } else if (weight >= 50 && weight < 70) {
          weightAdvice = {
            type: "weight",
            level: "normal",
            message: `Berat badan Anda ${weight} kg dalam rentang normal. (Catatan: Untuk analisis lebih akurat, mohon tambahkan tinggi badan)`,
            recommendations: [
              "Pertahankan pola makan seimbang dan teratur",
              "Olahraga rutin 3-4 kali seminggu (kardio + strength training)",
              "Timbang berat badan pada waktu yang sama setiap hari",
              "Konsumsi makanan bergizi: sayuran, buah, protein, karbohidrat kompleks",
              "Minum air putih minimal 8 gelas per hari",
              "Hindari makanan olahan dan tinggi gula",
            ],
          };
        } else if (weight >= 70 && weight < 85) {
          weightAdvice = {
            type: "weight",
            level: "pre_high",
            message: `Berat badan Anda ${weight} kg tergolong berlebih. (Catatan: Untuk analisis lebih akurat, mohon tambahkan tinggi badan)`,
            recommendations: [
              "Kurangi asupan kalori harian secara bertahap (deficit 300-500 kalori)",
              "Tingkatkan aktivitas fisik: olahraga 4-5 kali seminggu",
              "Kurangi konsumsi karbohidrat sederhana dan gula",
              "Perbanyak konsumsi sayuran dan protein tanpa lemak",
              "Kontrol porsi makan dan hindari makan berlebihan",
              "Konsultasi dengan ahli gizi untuk program diet yang sehat",
            ],
          };
        } else if (weight >= 85 && weight < 100) {
          weightAdvice = {
            type: "weight",
            level: "high",
            message: `Berat badan Anda ${weight} kg tergolong obesitas. (Catatan: Untuk analisis lebih akurat, mohon tambahkan tinggi badan)`,
            recommendations: [
              "Konsultasi segera dengan dokter untuk evaluasi kesehatan menyeluruh",
              "Mulai program penurunan berat badan dengan ahli gizi",
              "Kurangi asupan kalori secara signifikan (deficit 500-750 kalori)",
              "Olahraga rutin: kombinasi kardio dan strength training",
              "Hindari makanan cepat saji, minuman manis, dan makanan olahan",
              "Perbanyak konsumsi serat (sayuran, buah, biji-bijian)",
              "Makan dalam porsi kecil dan lebih sering",
            ],
          };
        } else {
          weightAdvice = {
            type: "weight",
            level: "warning",
            message: `Berat badan Anda ${weight} kg tergolong obesitas berat. (Catatan: Untuk analisis lebih akurat, mohon tambahkan tinggi badan)`,
            recommendations: [
              "Segera konsultasi dengan dokter untuk evaluasi kesehatan",
              "Program penurunan berat badan harus dibawah pengawasan medis",
              "Kurangi asupan kalori secara bertahap dan aman",
              "Olahraga dimulai dengan intensitas ringan, ditingkatkan bertahap",
              "Hindari diet ekstrem, pilih pendekatan yang sehat dan berkelanjutan",
              "Konsultasi dengan ahli gizi untuk rencana makan yang tepat",
              "Monitor kesehatan secara rutin (tekanan darah, gula darah, dll)",
            ],
          };
        }
      }

      advice.push(weightAdvice);
    }

    // Analisis Mood
    if (record.mood) {
      const mood = record.mood.toLowerCase();
      const negativeMoods = ["sad", "anxious", "stressed", "depressed"];
      const tiredMoods = ["tired", "exhausted", "fatigued"];

      if (tiredMoods.includes(mood)) {
        advice.push({
          type: "mood",
          level: "warning",
          message: `Anda merasa ${record.mood}. Istirahat yang cukup sangat penting.`,
          recommendations: [
            "Istirahat yang cukup (tidur 7-9 jam per hari)",
            "Hindari aktivitas yang terlalu melelahkan",
            "Minum air putih yang cukup",
            "Lakukan relaksasi ringan seperti meditasi atau peregangan",
            "Konsultasi dengan dokter jika kelelahan berlanjut",
          ],
        });
      } else if (negativeMoods.includes(mood)) {
        advice.push({
          type: "mood",
          level: "warning",
          message: `Mood Anda saat ini: ${record.mood}`,
          recommendations: [
            "Lakukan aktivitas yang Anda sukai",
            "Berolahraga atau meditasi",
            "Berbicara dengan teman atau keluarga",
            "Istirahat yang cukup",
            "Konsultasi dengan profesional kesehatan mental jika perlu",
          ],
        });
      } else {
        advice.push({
          type: "mood",
          level: "positive",
          message: `Mood Anda bagus: ${record.mood}`,
          recommendations: [
            "Pertahankan aktivitas positif",
            "Tetap aktif dan produktif",
          ],
        });
      }
    }

    res.json({
      message: "Saran kesehatan berhasil diambil",
      data: {
        latest_record: {
          id: record.id,
          created_at: record.created_at,
          blood_pressure_systolic: record.blood_pressure_systolic,
          blood_pressure_diastolic: record.blood_pressure_diastolic,
          blood_sugar: record.blood_sugar,
          weight: record.weight,
          height: record.height,
          mood: record.mood,
        },
        advice: advice,
      },
    });
  } catch (error) {
    res.status(500).json({
      message: "Gagal mengambil saran kesehatan",
      error: error.message,
    });
  }
};

