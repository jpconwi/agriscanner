<?php

namespace App\Services\Scans;

/** Creates a smaller inference-only copy while the original upload remains unchanged in storage. */
class AiImageOptimizer
{
    /** @return array{bytes: string, mime: string} */
    public function optimize(string $bytes, string $mime, int $width, int $height): array
    {
        $maxDimension = 1600;
        if ($width <= $maxDimension && $height <= $maxDimension) {
            return ['bytes' => $bytes, 'mime' => $mime];
        }
        if ($mime !== 'image/jpeg' || ! function_exists('imagecreatefromstring') || ! function_exists('imagejpeg')) {
            return ['bytes' => $bytes, 'mime' => $mime];
        }
        $source = @imagecreatefromstring($bytes);
        if ($source === false) {
            return ['bytes' => $bytes, 'mime' => $mime];
        }

        $scale = $maxDimension / max($width, $height);
        $targetWidth = max(1, (int) round($width * $scale));
        $targetHeight = max(1, (int) round($height * $scale));
        $target = imagecreatetruecolor($targetWidth, $targetHeight);
        imagecopyresampled($target, $source, 0, 0, 0, 0, $targetWidth, $targetHeight, $width, $height);
        ob_start();
        $written = imagejpeg($target, null, 85);
        $optimized = ob_get_clean();
        imagedestroy($source);
        imagedestroy($target);

        return $written && is_string($optimized) && strlen($optimized) < strlen($bytes)
            ? ['bytes' => $optimized, 'mime' => 'image/jpeg']
            : ['bytes' => $bytes, 'mime' => $mime];
    }
}
