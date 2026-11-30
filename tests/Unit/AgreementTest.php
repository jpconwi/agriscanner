<?php

namespace Tests\Unit;

use App\Services\Ai\AiAnalysisService;
use App\Services\Ai\Dto\AnalysisResult;
use PHPUnit\Framework\TestCase;

class AgreementTest extends TestCase
{
    private function r(string $label, bool $healthy = false): AnalysisResult
    {
        return new AnalysisResult('cloudflare', 'm', 'rice', $label, $healthy, null);
    }

    public function test_levels(): void
    {
        $this->assertSame('high', AiAnalysisService::agreement($this->r('Rice bug'), $this->r('rice bug')));
        $this->assertSame('high', AiAnalysisService::agreement($this->r('Rice: Stem borer'), $this->r('stem borer')));
        $this->assertSame('medium', AiAnalysisService::agreement($this->r('Rice bug'), $this->r('unknown')));
        $this->assertSame('low', AiAnalysisService::agreement($this->r('Rice bug'), $this->r('Brown planthopper')));
        $this->assertSame('low', AiAnalysisService::agreement($this->r('Rice bug'), $this->r('healthy', true)));
        $this->assertSame('high', AiAnalysisService::agreement($this->r('healthy', true), $this->r('healthy', true)));
    }
}
