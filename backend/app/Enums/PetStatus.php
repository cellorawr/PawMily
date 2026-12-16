<?php

namespace App\Enums;

/** Status hewan (blueprint 6.3). Adopted hanya setelah serah terima dikonfirmasi. */
enum PetStatus: string
{
    case Available = 'available';
    case Reserved = 'reserved';
    case Adopted = 'adopted';
    case Unavailable = 'unavailable';

    public function label(): string
    {
        return ucfirst($this->value);
    }
}
