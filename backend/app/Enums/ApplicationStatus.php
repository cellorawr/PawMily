<?php

namespace App\Enums;

/**
 * Status pengajuan adopsi (blueprint 6.1).
 * Flutter menampilkan "submitted" dan "under_review" sebagai tahap Under review.
 */
enum ApplicationStatus: string
{
    case Submitted = 'submitted';
    case UnderReview = 'under_review';
    case Interview = 'interview';
    case Approved = 'approved';
    case Rejected = 'rejected';
    case Cancelled = 'cancelled';
    case Completed = 'completed';

    public function label(): string
    {
        return match ($this) {
            self::Submitted => 'Submitted',
            self::UnderReview => 'Under review',
            self::Interview => 'Interview',
            self::Approved => 'Approved',
            self::Rejected => 'Not approved',
            self::Cancelled => 'Cancelled',
            self::Completed => 'Completed',
        };
    }

    /** Perpindahan status yang diizinkan (aturan keamanan #9: tidak boleh sembarangan). */
    public function allowedNext(): array
    {
        return match ($this) {
            self::Submitted => [self::UnderReview, self::Rejected, self::Cancelled],
            self::UnderReview => [self::Interview, self::Approved, self::Rejected, self::Cancelled],
            self::Interview => [self::Approved, self::Rejected, self::Cancelled],
            self::Approved => [self::Completed, self::Cancelled],
            self::Rejected, self::Cancelled, self::Completed => [],
        };
    }

    public function canMoveTo(self $to): bool
    {
        return in_array($to, $this->allowedNext(), true);
    }

    public function isTerminal(): bool
    {
        return $this->allowedNext() === [];
    }

    /** Status yang masih berjalan (belum selesai / ditutup). */
    public static function activeValues(): array
    {
        return [
            self::Submitted->value,
            self::UnderReview->value,
            self::Interview->value,
            self::Approved->value,
        ];
    }

    /** Status di mana adopter masih boleh membatalkan sendiri. */
    public function userCanCancel(): bool
    {
        return in_array($this, [self::Submitted, self::UnderReview, self::Interview], true);
    }
}
