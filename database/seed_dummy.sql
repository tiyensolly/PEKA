USE peka_db;

INSERT INTO users (id, name, email, password)
VALUES (
  1,
  'Tiyen',
  'tiyen@contoh.com',
  '$2y$12$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'
)
ON DUPLICATE KEY UPDATE name = VALUES(name);

INSERT INTO daily_logs (uuid, user_id, log_date, stress_level, ate_breakfast, ate_lunch, ate_dinner, symptoms, symptom_severity, triggers, note, is_favorite) VALUES
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 13 DAY), 2, 1, 1, 1, '["Tidak ada"]', 0, '[]', 'Hari cukup santai, makan teratur.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 12 DAY), 3, 1, 0, 1, '["Tidak ada"]', 0, '["Tugas"]', 'Mulai banyak tugas kuliah.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 11 DAY), 4, 0, 1, 0, '["Kembung"]', 1, '["Tugas","Kurang tidur"]', 'Telat sarapan karena kejar deadline.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 5, 0, 0, 1, '["Nyeri ulu hati","Mual"]', 3, '["Ujian","Kurang tidur"]', 'Begadang persiapan kuis.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 9 DAY), 4, 0, 1, 1, '["Perut perih"]', 2, '["Ujian"]', 'Masih kepikiran hasil ujian.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 8 DAY), 2, 1, 1, 1, '["Tidak ada"]', 0, '[]', 'Sudah mulai lega dan istirahat cukup.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 7 DAY), 3, 1, 1, 0, '["Tidak ada"]', 0, '["Organisasi"]', 'Rapat organisasi sore hari.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 6 DAY), 5, 0, 1, 0, '["Asam naik","Mual"]', 3, '["Tugas","Keuangan"]', 'Banyak pikiran hari ini.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 5 DAY), 4, 0, 0, 1, '["Nyeri ulu hati"]', 2, '["Kurang tidur"]', 'Lupa makan siang karena lembur tugas.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 4 DAY), 2, 1, 1, 1, '["Tidak ada"]', 0, '[]', 'Tidur lebih awal malam sebelumnya.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 3 DAY), 3, 1, 1, 1, '["Tidak ada"]', 0, '["Hubungan"]', 'Lumayan tenang walau agak capek.', 0),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 1, 1, 1, 1, '["Tidak ada"]', 0, '[]', 'Hari ini aku lagi luangin waktu hehehe... me time nih ceritanya', 1),
(UUID(), 1, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 5, 0, 1, 0, '["Mual"]', 3, '["Keuangan"]', 'Stres memikirkan pengeluaran minggu ini.', 0),
(UUID(), 1, CURDATE(), 4, 0, 1, 0, '["Nyeri ulu hati"]', 2, '["Tugas","Kurang tidur"]', 'Hari ini presentasi sampai siang', 0);