@php
    $pct = $scan['confidence'] === null ? null : round($scan['confidence'] * 100);
    $sections = [
        ['What you may see', $scan['symptoms']], ['Possible causes', $scan['contributing_factors']],
        [$scan['guidance_source'] === 'ai' ? 'What you can do now' : 'Treatment options', $scan['treatments']], ['Prevent it next time', $scan['prevention']],
    ];
    $label = $scan['disease']['name'] ?? $scan['predicted_label'] ?? null;
    $label = ($label === null || strtolower(trim($label)) === 'unknown') ? null : ucfirst($label);
@endphp
<div class="space-y-4">
    <div class="card grid gap-5 md:grid-cols-[minmax(0,2fr)_minmax(0,3fr)]">
        @if ($scan['image_url'])
            <img src="{{ $scan['image_url'] }}" alt="Scanned crop" class="aspect-[4/3] w-full rounded-lg object-cover">
        @else
            <div class="flex aspect-[4/3] items-center justify-center rounded-lg bg-sand-200/50 text-sm text-ink-soft">Image unavailable</div>
        @endif
        <div>
            <div class="flex flex-wrap items-center gap-2">
                <span class="badge {{ $scan['is_healthy'] ? 'badge-success' : 'badge-warning' }}">{{ $scan['is_healthy'] ? 'Appears healthy' : ($scan['guidance_source'] === 'ai' ? 'AI suggestion · unconfirmed' : 'Possible issue') }}</span>
                @if ($scan['status'] !== 'completed')<span class="badge badge-danger">{{ $scan['status'] }}</span>@endif
            </div>
            <h2 class="mt-3 text-3xl font-semibold text-forest-950">{{ $scan['is_healthy'] ? 'No disease detected' : ($label ?? 'Unidentified condition') }}</h2>
            <p class="mt-1 text-sm text-ink-soft">Crop: {{ $scan['crop']['name'] ?? ($scan['crop_label'] ? ucfirst($scan['crop_label']) : 'Not determined') }} <span class="text-xs">(detected automatically)</span></p>
            @if ($scan['summary'])<p class="mt-3 text-sm text-ink">{{ $scan['summary'] }}</p>@endif

            @if ($pct !== null)
            <div class="mt-5">
                <p class="text-sm font-semibold text-forest-950">AI confidence: {{ $pct }}%</p>
                <div class="mt-1 h-2.5 overflow-hidden rounded-full bg-sand-200/70"><div class="h-full rounded-full bg-leaf-500" style="width: {{ $pct }}%"></div></div>
                <p class="mt-1 text-xs text-ink-soft">This is how sure the AI is about its label; it does not confirm the cause.</p>
            </div>
            @endif

            <p class="mt-4 text-sm text-ink-soft">Scanned @date($scan['created_at'])</p>
            <details class="mt-2">
                <summary class="cursor-pointer text-xs text-ink-soft">Technical details</summary>
                <dl class="mt-2 grid grid-cols-2 gap-3 text-xs">
                    <div><dt class="text-ink-soft">AI provider</dt><dd class="font-medium">{{ $scan['provider'] ?? '—' }}</dd></div>
                    <div><dt class="text-ink-soft">AI model</dt><dd class="truncate font-medium" title="{{ $scan['model'] }}">{{ $scan['model'] ?? '—' }}</dd></div>
                </dl>
            </details>
        </div>
    </div>

    @if ($scan['status'] !== 'completed')
        <div class="card border-amber-300 bg-amber-50 text-sm text-amber-900">This scan has not completed analysis. {{ $scan['failure_message'] ?? 'You can delete it and try again.' }}</div>
    @endif

    @if ($scan['guidance_source'] === 'ai')
        <div class="card border-amber-300 bg-amber-50 text-amber-950">
            <h3 class="font-semibold">This is a suggestion, not a confirmed diagnosis</h3>
            <p class="mt-1 text-sm">The AI could not match this result to the verified crop guide. The notes below are general, may be wrong, and cannot confirm the cause from a photo. Ask your Municipal Agriculture Office or local agricultural technician before treating the plant.</p>
        </div>
    @elseif ($scan['guidance_source'] === 'conflict')
        <div class="card border-amber-300 bg-amber-50 text-sm text-amber-900">The model suggested a condition listed for a different crop in your reference library. No diagnosis or disease-specific guidance is shown. Please ask a local agricultural technician to assess the plant.</div>
    @endif

    <div class="grid gap-4 md:grid-cols-2">
        @foreach ($sections as [$title, $items])
            @if (count($items))
                <div class="card">
                    <h3 class="mb-3 text-base font-semibold text-forest-950">{{ $title }}</h3>
                    <ul class="space-y-1.5 text-sm text-ink">
                        @foreach ($items as $item)<li class="flex gap-2"><span class="mt-2 h-1.5 w-1.5 shrink-0 rounded-full bg-leaf-500"></span>{{ $item }}</li>@endforeach
                    </ul>
                </div>
            @endif
        @endforeach
    </div>

    @if ($scan['follow_up'])
        <div class="card"><h3 class="mb-2 text-base font-semibold text-forest-950">Follow-up monitoring</h3><p class="text-sm text-ink">{{ $scan['follow_up'] }}</p></div>
    @endif

    @if (!empty($scan['fpa_treatments']))
        <section class="card">
            <h3 class="text-lg font-semibold text-forest-950">FPA-registered products to discuss with your MAO</h3>
            <p class="mb-4 mt-1 text-sm text-ink-soft">These products appear in the FPA registry for this crop and condition (dataset dated October 31, 2026). A match is not a treatment recommendation. Ask your Municipal Agriculture Office (MAO) to confirm the product is suitable and currently registered before use.</p>
            <div class="space-y-3">
                @foreach ($scan['fpa_treatments'] as $product)
                    <article class="rounded-lg border border-sand-300 p-4">
                        <div class="flex flex-wrap items-start justify-between gap-2">
                            <h4 class="text-base font-semibold text-forest-950">{{ $product['product_name'] ?? 'Registered product' }}</h4>
                            @if (!empty($product['use_type']))<span class="badge badge-neutral">{{ $product['use_type'] }}</span>@endif
                        </div>
                        <p class="mt-2 text-sm text-ink"><span class="font-medium">Active ingredient:</span> {{ $product['active_ingredient'] ?? 'Not listed in this record' }}</p>
                        @if (!empty($product['target_pests']))
                            <p class="mt-2 text-sm text-ink"><span class="font-medium">Registered for:</span> {{ $product['target_pests'] }}</p>
                        @endif

                        @php
                            $useDetails = [
                                'Rate on FPA record' => 'recommended_rate',
                                'Wait before harvest (PHI)' => 'phi',
                                'Wait before re-entering field' => 're_entry_period',
                            ];
                            $hasUseDetails = collect($useDetails)->contains(fn ($key) => !empty($product[$key]) && $product[$key] !== '-');
                        @endphp
                        @if ($hasUseDetails)
                            <dl class="mt-4 grid gap-3 sm:grid-cols-2">
                                @foreach ($useDetails as $labelText => $key)
                                    @if (!empty($product[$key]) && $product[$key] !== '-')
                                        <div class="rounded-md bg-paper p-3">
                                            <dt class="text-sm font-semibold text-forest-950">{{ $labelText }}</dt>
                                            <dd class="mt-1 text-sm text-ink">{{ $product[$key] }}</dd>
                                            @if ($key === 'phi')<p class="mt-1 text-xs text-ink-soft">Time to wait between the last application and harvest.</p>@endif
                                            @if ($key === 're_entry_period')<p class="mt-1 text-xs text-ink-soft">Time to wait before people can safely enter the treated area.</p>@endif
                                        </div>
                                    @endif
                                @endforeach
                            </dl>
                        @endif

                        <details class="mt-3 border-t border-sand-200 pt-3">
                            <summary class="cursor-pointer text-sm font-medium text-forest-800">Registration and safety details</summary>
                            <dl class="mt-3 grid gap-x-4 gap-y-3 text-sm sm:grid-cols-2">
                                @foreach ([
                                    'FPA registration number' => 'registration_no',
                                    'Registration expiry' => 'expiry_date',
                                    'Toxicity category' => 'toxicity_category',
                                    'Company' => 'company',
                                ] as $labelText => $key)
                                    @if (!empty($product[$key]) && $product[$key] !== '-')
                                        <div><dt class="text-ink-soft">{{ $labelText }}</dt><dd class="font-medium text-ink">{{ $product[$key] }}</dd></div>
                                    @endif
                                @endforeach
                            </dl>
                        </details>
                    </article>
                @endforeach
            </div>
        </section>
    @endif

    <p class="rounded-lg bg-sand-200/40 px-4 py-3 text-xs text-ink-soft">{{ $scan['disclaimer'] }}</p>
</div>
