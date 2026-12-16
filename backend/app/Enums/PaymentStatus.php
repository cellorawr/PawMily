<?php

namespace App\Enums;

/** Status pembayaran (blueprint 6.2). Paid hanya setelah validasi admin. */
enum PaymentStatus: string
{
    case PendingPayment = 'pending_payment';
    case AwaitingConfirmation = 'awaiting_confirmation';
    case Rejected = 'rejected';
    case Paid = 'paid';
    case Expired = 'expired';
    case Cancelled = 'cancelled';

    public function label(): string
    {
        return match ($this) {
            self::PendingPayment => 'Awaiting payment',
            self::AwaitingConfirmation => 'Awaiting confirmation',
            self::Rejected => 'Proof rejected',
            self::Paid => 'Paid',
            self::Expired => 'Expired',
            self::Cancelled => 'Cancelled',
        };
    }

    /** Status di mana user masih harus membayar dan tenggat berlaku. */
    public function isUnpaid(): bool
    {
        return in_array($this, [self::PendingPayment, self::Rejected], true);
    }
}
