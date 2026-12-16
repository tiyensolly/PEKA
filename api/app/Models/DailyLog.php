<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

class DailyLog extends Model
{
    protected $fillable = [
        'log_date',
        'stress_level',
        'ate_breakfast',
        'ate_lunch',
        'ate_dinner',
        'symptoms',
        'symptom_severity',
        'triggers',
        'note',
        'photo_path',
        'is_favorite',
    ];

    protected $appends = ['photo_url'];

    protected function casts(): array
    {
        return [
            'log_date' => 'date:Y-m-d',
            'stress_level' => 'integer',
            'ate_breakfast' => 'boolean',
            'ate_lunch' => 'boolean',
            'ate_dinner' => 'boolean',
            'symptoms' => 'array',
            'symptom_severity' => 'integer',
            'triggers' => 'array',
            'is_favorite' => 'boolean',
        ];
    }

    protected static function booted(): void
    {
        static::creating(function (DailyLog $log) {
            if (empty($log->uuid)) {
                $log->uuid = (string) Str::uuid();
            }
        });
    }

    public function getRouteKeyName(): string
    {
        return 'uuid';
    }

    public function getPhotoUrlAttribute(): ?string
    {
        if (!$this->photo_path) {
            return null;
        }
        return url('api/files/' . $this->photo_path);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}