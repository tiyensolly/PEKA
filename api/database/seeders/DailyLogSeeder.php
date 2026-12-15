<?php

namespace Database\Seeders;

use App\Models\DailyLog;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Database\Seeder;

class DailyLogSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::firstOrCreate(
            ['email' => 'tiyen@contoh.com'],
            ['name' => 'Tiyen', 'password' => 'password123']
        );

        $samples = [
            [13, 2, true, true, true, ['Tidak ada'], 0, [], 'Hari cukup santai, makan teratur.', false],
            [12, 3, true, false, true, ['Tidak ada'], 0, ['Tugas'], 'Mulai banyak tugas kuliah.', false],
            [11, 4, false, true, false, ['Kembung'], 1, ['Tugas', 'Kurang tidur'], 'Telat sarapan karena kejar deadline.', false],
            [10, 5, false, false, true, ['Nyeri ulu hati', 'Mual'], 3, ['Ujian', 'Kurang tidur'], 'Begadang persiapan kuis.', false],
            [9, 4, false, true, true, ['Perut perih'], 2, ['Ujian'], 'Masih kepikiran hasil ujian.', false],
            [8, 2, true, true, true, ['Tidak ada'], 0, [], 'Sudah mulai lega dan istirahat cukup.', false],
            [7, 3, true, true, false, ['Tidak ada'], 0, ['Organisasi'], 'Rapat organisasi sore hari.', false],
            [6, 5, false, true, false, ['Asam naik', 'Mual'], 3, ['Tugas', 'Keuangan'], 'Banyak pikiran hari ini.', false],
            [5, 4, false, false, true, ['Nyeri ulu hati'], 2, ['Kurang tidur'], 'Lupa makan siang karena lembur tugas.', false],
            [4, 2, true, true, true, ['Tidak ada'], 0, [], 'Tidur lebih awal malam sebelumnya.', false],
            [3, 3, true, true, true, ['Tidak ada'], 0, ['Hubungan'], 'Lumayan tenang walau agak capek.', false],
            [2, 1, true, true, true, ['Tidak ada'], 0, [], 'Hari ini aku lagi luangin waktu hehehe... me time nih ceritanya', true],
            [1, 5, false, true, false, ['Mual'], 3, ['Keuangan'], 'Stres memikirkan pengeluaran minggu ini.', false],
            [0, 4, false, true, false, ['Nyeri ulu hati'], 2, ['Tugas', 'Kurang tidur'], 'Hari ini presentasi sampai siang', false],
        ];

        foreach ($samples as $row) {
            DailyLog::updateOrCreate(
                [
                    'user_id' => $user->id,
                    'log_date' => Carbon::today()->subDays($row[0])->toDateString(),
                ],
                [
                    'stress_level' => $row[1],
                    'ate_breakfast' => $row[2],
                    'ate_lunch' => $row[3],
                    'ate_dinner' => $row[4],
                    'symptoms' => $row[5],
                    'symptom_severity' => $row[6],
                    'triggers' => $row[7],
                    'note' => $row[8],
                    'is_favorite' => $row[9],
                ]
            );
        }
    }
}