<?php

namespace Tests\Feature;

use App\Services\Ai\AiAnalysisService;
use App\Services\Ai\Dto\AnalysisResult;
use App\Services\Ai\Dto\ImagePayload;
use App\Services\Ai\Exceptions\ProviderException;
use Tests\Fakes\FakeVisionProvider;
use Tests\TestCase;

class SecondOpinionTest extends TestCase
{
    private function res(string $label, string $model = 'm1', ?float $confidence = null): AnalysisResult
    {
        return new AnalysisResult('cloudflare', $model, 'rice', $label, false, $confidence);
    }

    private function service(FakeVisionProvider $main, ?FakeVisionProvider $verifier): AiAnalysisService
    {
        return new AiAnalysisService(['cloudflare' => $main], ['cloudflare'], 0, 0, 0, $verifier);
    }

    private function image(): ImagePayload
    {
        return new ImagePayload('x', 'image/jpeg');
    }

    public function test_records_agreement_from_a_second_model(): void
    {
        $out = $this->service(
            new FakeVisionProvider('cloudflare', [$this->res('Rice bug')]),
            new FakeVisionProvider('verifier', [$this->res('Brown planthopper', 'm2')]),
        )->analyze($this->image());

        $this->assertSame('low', $out->alternatives[0]['agreement']);
        $this->assertSame('Brown planthopper', $out->alternatives[0]['label']);
        $this->assertSame('Rice bug', $out->conditionLabel, 'the first answer is never replaced');
    }

    public function test_a_failing_second_model_leaves_the_first_answer_alone(): void
    {
        $out = $this->service(
            new FakeVisionProvider('cloudflare', [$this->res('Rice bug')]),
            new FakeVisionProvider('verifier', [new ProviderException('timeout', 'x', true)]),
        )->analyze($this->image());

        $this->assertSame([], $out->alternatives);
    }

    public function test_no_second_call_when_a_real_probability_exists_or_no_verifier_is_set(): void
    {
        $verifier = new FakeVisionProvider('verifier', [$this->res('Rice bug', 'm2')]);
        $this->service(new FakeVisionProvider('cloudflare', [$this->res('Rice bug', 'm1', 0.9)]), $verifier)->analyze($this->image());
        $this->assertSame(0, $verifier->calls);

        $out = $this->service(new FakeVisionProvider('cloudflare', [$this->res('Rice bug')]), null)->analyze($this->image());
        $this->assertSame([], $out->alternatives);
    }
}
