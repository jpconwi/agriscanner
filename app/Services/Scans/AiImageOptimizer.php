<?php

namespace App\Services\Scans;

/** Creates a smaller inference-only copy while the original upload remains unchanged in storage. */
class AiImageOptimizer
{
    private const MAX_DIMENSION = 1600;

    private const MAX_INFERENCE_BYTES = 2 * 1024 * 1024;

    /** @return array{bytes: string, mime: string} */
    public function optimize(string $bytes, string $mime, int $width, int $height): array
    {
        $needsResize = $width > self::MAX_DIMENSION || $height > self::MAX_DIMENSION;
        $needsCompression = strlen($bytes) > self::MAX_INFERENCE_BYTES;
        if (! $needsResize && ! $needsCompression) {
            return ['bytes' => $bytes, 'mime' => $mime];
        }
        if (! function_exists('imagecreatefromstring') || ! function_exists('imagejpeg')) {
            return ['bytes' => $bytes, 'mime' => $mime];
        }
        $source = @imagecreatefromstring($bytes);
        if ($source === false) {
            return ['bytes' => $bytes, 'mime' => $mime];
        }

        $scale = min(1, self::MAX_DIMENSION / max($width, $height));
        $targetWidth = max(1, (int) round($width * $scale));
        $targetHeight = max(1, (int) round($height * $scale));
        $target = imagecreatetruecolor($targetWidth, $targetHeight);
        $background = imagecolorallocate($target, 255, 255, 255);
        imagefill($target, 0, 0, $background);
        imagecopyresampled($target, $source, 0, 0, 0, 0, $targetWidth, $targetHeight, $width, $height);
        ob_start();
        $written = imagejpeg($target, null, 82);
        $optimized = ob_get_clean();
        imagedestroy($source);
        imagedestroy($target);

        return $written && is_string($optimized) && ($needsResize || strlen($optimized) < strlen($bytes))
            ? ['bytes' => $optimized, 'mime' => 'image/jpeg']
            : ['bytes' => $bytes, 'mime' => $mime];
    }
}
