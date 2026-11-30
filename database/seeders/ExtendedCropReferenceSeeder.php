<?php

namespace Database\Seeders;

use App\Models\Crop;
use App\Models\Disease;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

/** Common crop-specific diseases and pests for Philippine farms. Products remain in the FPA registry only. */
class ExtendedCropReferenceSeeder extends Seeder
{
    public function run(): void
    {
        foreach ($this->entries() as $cropName => $cropData) {
            $crop = Crop::updateOrCreate(
                ['name' => $cropName],
                ['scientific_name' => $cropData['scientific_name'], 'description' => $cropData['description']],
            );

            foreach ($cropData['conditions'] as [$name, $agent, $symptoms, $factors, $actions, $prevention]) {
                $disease = Disease::updateOrCreate(
                    ['crop_id' => $crop->id, 'slug' => Str::slug($name)],
                    [
                        'name' => $name,
                        'description' => $agent,
                        'severity' => $this->severityFor($name),
                        'follow_up' => 'Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.',
                    ],
                );
                $disease->syncReference($symptoms, $factors, $actions, $prevention);
            }
        }
    }

    private function severityFor(string $name): string
    {
        return in_array(Str::slug($name), [
            'fall-armyworm', 'corn-downy-mildew', 'rice-tungro', 'banana-bunchy-top',
            'fusarium-wilt-of-banana', 'citrus-greening', 'citrus-canker',
            'cacao-vascular-streak-dieback', 'bacterial-wilt', 'pepper-bacterial-wilt',
            'cassava-mosaic-disease', 'cassava-bacterial-blight', 'ginger-bacterial-wilt',
        ], true) ? 'high' : 'moderate';
    }

    /** @return array<string, array{scientific_name: string, description: string, conditions: list<array>}> */
    private function entries(): array
    {
        return [
            'Corn' => [
                'scientific_name' => 'Zea mays', 'description' => 'Maize / corn.',
                'conditions' => [
                    ['Fall armyworm', 'Spodoptera frugiperda larvae feed in the whorl and can damage leaves and growing points.', ['Ragged, window-pane feeding and holes in whorl leaves', 'Fresh sawdust-like frass in the whorl', 'Larvae may be visible deep in the whorl'], ['Warm weather and overlapping corn crops can support repeated generations'], ['Scout whorls early; hand-pick egg masses and small larvae where practical; conserve natural enemies'], ['Plant on a coordinated schedule where possible, remove volunteer corn, and use locally recommended resistant hybrids']],
                    ['Corn downy mildew', 'Peronosclerospora species cause systemic infection, especially in young corn.', ['Pale yellow stripes parallel to leaf veins', 'White downy growth on leaf undersides in humid mornings', 'Stunted plants or malformed tassels in severe cases'], ['Warm humid weather and infected volunteer or ratoon corn'], ['Remove and destroy severely affected plants; ask the MAO to confirm the pathogen'], ['Use certified seed and locally recommended resistant hybrids; remove volunteer corn']],
                    ['Corn smut', 'Ustilago maydis forms galls on corn tissues.', ['Swollen galls on ears, tassels, leaves or stalks that later darken and release black spores'], ['Wounds, plant stress and warm growing conditions'], ['Remove galls before they rupture and dispose of them away from the field'], ['Avoid injuring plants during field work and remove infected residue after harvest']],
                    ['Corn earworm', 'Helicoverpa armigera larvae feed on silks and developing ears.', ['Chewed silks and kernels near the ear tip', 'Frass at the ear opening', 'Larvae may be present inside the ear'], ['Warm weather and continuous host crops'], ['Inspect ears and remove infested plant parts where practical; conserve natural enemies'], ['Synchronize planting where possible and destroy crop residues after harvest']],
                ],
            ],
            'Rice' => [
                'scientific_name' => 'Oryza sativa', 'description' => 'Staple cereal grown in paddy or upland systems.',
                'conditions' => [
                    ['Sheath blight', 'Rhizoctonia solani infects leaf sheaths and can spread into the canopy.', ['Oval green-grey lesions on lower sheaths that enlarge with brown margins', 'Lesions may join and move upward in a dense canopy'], ['Warm humid weather, dense planting and excessive nitrogen'], ['Reduce excessive nitrogen and manage water and canopy density with local advice'], ['Use balanced fertilizer, suitable spacing and clean field edges']],
                    ['Rice tungro', 'Rice tungro disease is caused by a virus complex spread mainly by green leafhoppers.', ['Yellow to orange leaves', 'Stunted plants and reduced tillering', 'Uneven growth in patches of the field'], ['Presence of viruliferous leafhoppers and overlapping rice crops'], ['Remove infected plants early where practical and ask the MAO to confirm the disease'], ['Plant resistant varieties recommended locally and coordinate planting dates']],
                    ['False smut', 'Ustilaginoidea virens infects rice florets around flowering.', ['Velvety green to orange balls replacing individual grains in the panicle'], ['Wet, humid weather around heading and excess nitrogen'], ['Remove infected panicles before harvest and avoid spreading spores'], ['Use clean seed, balanced nitrogen and varieties recommended for the area']],
                    ['Rice black bug', 'Scotinophara coarctata adults and nymphs feed on rice stems.', ['Dark bugs clustered near the base of tillers', 'Yellowing, wilting or deadheart symptoms in patches'], ['Dense crop growth, grassy field margins and overlapping crops'], ['Check plant bases at dusk and conserve natural enemies; seek local action-threshold advice'], ['Keep bunds and field margins managed and synchronize planting where possible']],
                    ['Rice hispa', 'Dicladispa armigera adults and larvae scrape rice leaves.', ['White parallel streaks or scraped patches on leaves', 'Adults are small, dark and spiny beetles'], ['Warm humid conditions and grassy hosts near fields'], ['Hand-pick adults or clip heavily damaged leaves when practical'], ['Remove grassy hosts and avoid excessive nitrogen']],
                ],
            ],
            'Mango' => [
                'scientific_name' => 'Mangifera indica', 'description' => 'Tropical fruit tree, including Carabao mango.',
                'conditions' => [
                    ['Anthracnose', 'Colletotrichum species cause blossom, leaf and fruit lesions.', ['Dark irregular spots on leaves and flowers', 'Black sunken lesions on fruit, often enlarging during ripening'], ['Warm rainy weather, high humidity and prolonged surface wetness'], ['Prune for airflow, remove infected fallen material and avoid handling wet plants'], ['Maintain an open canopy and harvest carefully to prevent fruit wounds']],
                    ['Mango scab', 'Elsinoe mangiferae causes scabby lesions on young tissues.', ['Raised, corky brown lesions on fruit, leaves or young shoots', 'Fruit lesions may crack as fruit grows'], ['Frequent rain and prolonged wetness on young growth'], ['Remove affected fallen fruit and prune to improve airflow'], ['Use clean planting material and keep the canopy open']],
                    ['Mango stem-end rot', 'Postharvest fungi can enter through the fruit stem end.', ['Dark rot beginning around the stem end and spreading through ripe fruit'], ['Latent infections, warm humid conditions and harvest wounds'], ['Use clean harvest tools and remove rotting fruit from storage'], ['Harvest gently and keep containers and storage areas clean']],
                    ['Mango fruit fly', 'Bactrocera species larvae develop inside fruit.', ['Puncture marks or soft spots on fruit', 'Maggots and internal decay may appear when fruit is cut'], ['Warm weather, fallen fruit and unmanaged host plants'], ['Collect and destroy fallen and infested fruit; use orchard sanitation'], ['Bag developing fruit where practical and harvest ripe fruit promptly']],
                    ['Mango leafhopper', 'Idioscopus species feed on panicles and young shoots.', ['Small hoppers on panicles', 'Sticky honeydew or sooty mould and poor flower set'], ['Dry spells during flowering followed by humid weather can favor buildup'], ['Monitor panicles during flowering and conserve predators and parasitoids'], ['Prune crowded canopies and remove alternate weed hosts']],
                ],
            ],
            'Banana' => [
                'scientific_name' => 'Musa spp.', 'description' => 'Banana and plantain crops.',
                'conditions' => [
                    ['Black sigatoka', 'Pseudocercospora fijiensis causes a damaging leaf spot disease.', ['Small reddish-brown streaks that lengthen and darken', 'Spots develop grey centres and may merge into large dead areas'], ['Warm humid weather, frequent rain and long leaf wetness'], ['Remove heavily infected leaves where practical and improve airflow'], ['Use clean planting material, maintain spacing and remove infected leaf debris']],
                    ['Banana bunchy top', 'Banana bunchy top virus is spread by banana aphids and infected planting material.', ['Dark green streaks on leaf midribs and petioles', 'Narrow, upright leaves bunch at the crown', 'Stunted plants and small or malformed bunches'], ['Infected suckers and movement of aphid vectors'], ['Isolate and report suspect plants; remove infected mats following MAO guidance'], ['Use certified disease-free planting material and control movement of suckers']],
                    ['Fusarium wilt of banana', 'Fusarium oxysporum f. sp. cubense causes vascular wilt.', ['Older leaves yellow and collapse around the pseudostem', 'Brown to reddish vascular discoloration inside the corm or pseudostem'], ['Infested soil, contaminated tools and movement of infected planting material'], ['Do not move soil or suckers from suspect mats; contact the MAO for confirmation'], ['Use clean planting material, disinfect tools and avoid moving contaminated soil']],
                    ['Banana corm weevil', 'Cosmopolites sordidus larvae tunnel through the corm.', ['Dark adult weevils near the plant base', 'Tunnels and galleries in the corm', 'Weak plants, poor bunch development or toppling'], ['Old corm residues and continuous banana cropping'], ['Remove old corms and inspect planting material before replanting'], ['Use clean suckers and field sanitation; rotate out of heavily infested plots']],
                ],
            ],
            'Pineapple' => [
                'scientific_name' => 'Ananas comosus', 'description' => 'Tropical fruit crop.',
                'conditions' => [
                    ['Pineapple heart and root rot', 'Phytophthora species cause rot of the growing point and roots.', ['Water-soaked discoloration and soft rot at the plant heart', 'Leaves loosen or pull out easily and may have a foul smell'], ['Waterlogged soil, poor drainage and infected planting material'], ['Remove rotting plants and improve drainage; confirm with the MAO'], ['Plant healthy slips or suckers on well-drained beds and avoid waterlogging']],
                    ['Pineapple mealybug wilt', 'Pineapple mealybug wilt-associated viruses are spread by mealybugs.', ['Leaves turn reddish or yellow, curl and wilt from the tips', 'Plants become stunted and fruit growth is poor', 'Mealybugs may be present at leaf bases or roots'], ['Mealybugs, ants and infected planting material'], ['Remove severely affected plants and manage ants and mealybugs with local IPM advice'], ['Use clean planting material and control weeds and ant movement']],
                ],
            ],
            'Papaya' => [
                'scientific_name' => 'Carica papaya', 'description' => 'Tropical fruit crop.',
                'conditions' => [
                    ['Papaya ringspot', 'Papaya ringspot virus is transmitted by aphids.', ['Mosaic and distortion on young leaves', 'Dark green oily streaks on petioles or stems', 'C-shaped rings or spots on fruit'], ['Aphid vectors and infected papaya plants nearby'], ['Remove confirmed infected plants promptly and avoid moving them through healthy plots'], ['Use clean seedlings, remove volunteer papaya and manage weeds that host aphids']],
                    ['Papaya anthracnose', 'Colletotrichum species cause fruit infection, often evident during ripening.', ['Small water-soaked spots that become sunken dark lesions on fruit', 'Lesions may merge as fruit ripens'], ['Warm humid weather, rain and fruit wounds'], ['Remove infected fruit and handle harvest carefully'], ['Keep orchard sanitation and avoid bruising fruit']],
                    ['Papaya fruit fly', 'Toxotrypana curvicauda and related fruit flies lay eggs in developing fruit.', ['Puncture marks on fruit', 'Internal softening, decay or larvae in cut fruit'], ['Warm weather and infested fallen fruit'], ['Collect and destroy infested and fallen fruit'], ['Bag fruit where practical and maintain sanitation']],
                ],
            ],
            'Citrus' => [
                'scientific_name' => 'Citrus spp.', 'description' => 'Citrus fruits including oranges, pomelo and related crops.',
                'conditions' => [
                    ['Citrus greening', 'Candidatus Liberibacter species cause huanglongbing and are spread by Asian citrus psyllids.', ['Blotchy yellowing that is not symmetrical across the leaf midrib', 'Small, misshapen fruit with bitter taste', 'Twig dieback and uneven canopy decline'], ['Infected planting material and psyllid vectors'], ['Report suspect trees to the MAO or plant quarantine office for confirmation'], ['Use certified disease-free seedlings and monitor psyllids']],
                    ['Citrus canker', 'Xanthomonas citri causes a contagious bacterial disease.', ['Raised corky lesions with yellow halos on leaves, twigs or fruit', 'Lesions may appear on both sides of leaves'], ['Wind-driven rain, typhoons and movement of infected plants'], ['Avoid handling wet trees and seek local confirmation before pruning or removal'], ['Use clean planting material, disinfect tools and maintain windbreaks where suitable']],
                    ['Citrus psyllid', 'Diaphorina citri feeds on young citrus flush and vectors citrus greening.', ['Tiny mottled psyllids on new shoots', 'Curled or distorted young leaves and waxy nymph secretions'], ['Repeated tender flush and warm conditions'], ['Inspect new flush and conserve natural enemies; report possible greening symptoms'], ['Use clean seedlings and remove unmanaged citrus hosts near orchards']],
                ],
            ],
            'Calamansi' => [
                'scientific_name' => 'Citrus × microcarpa', 'description' => 'Philippine lime and citrus crop.',
                'conditions' => [
                    ['Citrus greening', 'Candidatus Liberibacter species cause huanglongbing and are spread by Asian citrus psyllids.', ['Blotchy yellowing that is not symmetrical across the leaf midrib', 'Small, misshapen fruit and twig dieback'], ['Infected planting material and psyllid vectors'], ['Report suspect trees to the MAO for confirmation'], ['Use certified seedlings and monitor psyllids on new flush']],
                    ['Citrus canker', 'Xanthomonas citri causes a contagious bacterial disease.', ['Raised corky lesions with yellow halos on leaves, twigs or fruit'], ['Wind-driven rain, typhoons and movement of infected plants'], ['Avoid handling wet trees and seek local advice before pruning'], ['Use clean seedlings, disinfect tools and reduce wind injury']],
                    ['Citrus aphid', 'Aphis species feed on young citrus shoots and can transmit viruses.', ['Colonies of soft-bodied insects on tender shoots', 'Curled leaves and sticky honeydew'], ['Tender flush and warm weather'], ['Prune only heavily infested shoots where practical and conserve natural enemies'], ['Avoid excess nitrogen and monitor new growth']],
                ],
            ],
            'Cacao' => [
                'scientific_name' => 'Theobroma cacao', 'description' => 'Tropical tree crop.',
                'conditions' => [
                    ['Cacao black pod', 'Phytophthora species cause pod rot.', ['Brown water-soaked lesions on pods that expand rapidly', 'White growth may appear on the pod surface in humid weather'], ['Frequent rain, high humidity and poor airflow'], ['Remove infected pods and keep them off the soil; prune for airflow'], ['Harvest regularly, maintain shade and drainage, and remove diseased pods']],
                    ['Cacao vascular streak dieback', 'Ceratobasidium theobromae causes vascular streak dieback.', ['Yellowing leaves with green islands', 'Leaf fall and dieback of branches', 'Brown streaks in vascular tissue'], ['Wet humid weather and infected planting material'], ['Prune affected branches well below visible symptoms and destroy them'], ['Use clean planting material, prune for airflow and sanitize tools']],
                    ['Cacao pod borer', 'Conopomorpha cramerella larvae develop inside cacao pods.', ['Uneven pod ripening and hard, mottled pods', 'Seeds stick together and are difficult to separate'], ['Unharvested pods and continuous pod availability'], ['Harvest pods frequently and destroy infested pods after opening'], ['Bag pods where locally practiced and maintain frequent harvest sanitation']],
                ],
            ],
            'Coffee' => [
                'scientific_name' => 'Coffea spp.', 'description' => 'Coffee crop including Arabica and Robusta.',
                'conditions' => [
                    ['Coffee leaf rust', 'Hemileia vastatrix causes rust disease on coffee leaves.', ['Pale yellow spots on upper leaf surfaces', 'Orange powdery pustules on leaf undersides', 'Premature leaf fall in severe cases'], ['Humid weather, leaf wetness and dense shade'], ['Remove fallen infected leaves and prune for airflow'], ['Use locally recommended resistant varieties and balanced shade']],
                    ['Coffee berry borer', 'Hypothenemus hampei adults bore into coffee berries and seeds.', ['Small entry holes near the berry tip', 'Damaged or hollow beans and premature berry drop'], ['Unharvested berries and continuous fruit availability'], ['Harvest ripe berries completely and collect fallen or leftover berries'], ['Maintain frequent harvesting and sanitation between seasons']],
                ],
            ],
            'Eggplant' => [
                'scientific_name' => 'Solanum melongena', 'description' => 'Warm-season fruiting vegetable.',
                'conditions' => [
                    ['Eggplant fruit and shoot borer', 'Leucinodes orbonalis larvae tunnel into shoots and fruits.', ['Wilted shoots with entry holes and frass', 'Small holes and internal tunneling in fruits'], ['Warm humid conditions and infested crop residues'], ['Remove and destroy bored shoots and fruits during scouting'], ['Use crop rotation, field sanitation and pheromone or biological control advice from the MAO']],
                    ['Bacterial wilt', 'Ralstonia solanacearum causes vascular wilt in solanaceous crops.', ['Sudden wilting while leaves remain green', 'Brown vascular tissue; bacterial streaming may be visible in water'], ['Warm wet soil and contaminated water, tools or transplants'], ['Remove wilted plants with roots and avoid moving contaminated soil'], ['Use clean seedlings, rotate with non-host crops and improve drainage']],
                    ['Eggplant anthracnose', 'Colletotrichum species cause fruit lesions.', ['Sunken dark spots on fruit that may enlarge and develop orange-pink spore masses'], ['Warm humid weather, rain and fruit injury'], ['Remove affected fruit and avoid harvesting wet plants'], ['Use clean seedlings, rotate crops and handle fruit gently']],
                ],
            ],
            'Cabbage' => [
                'scientific_name' => 'Brassica oleracea var. capitata', 'description' => 'Cool-season leafy vegetable.',
                'conditions' => [
                    ['Black rot', 'Xanthomonas campestris pv. campestris causes a bacterial disease of brassicas.', ['Yellow V-shaped lesions from leaf margins', 'Blackened veins and wilting leaves'], ['Warm wet weather, contaminated seed and splashing water'], ['Remove affected plants and avoid working among wet plants'], ['Use clean seed, rotate crops and sanitize tools']],
                    ['Clubroot', 'Plasmodiophora brassicae causes swollen roots and poor water uptake.', ['Swollen or club-shaped roots', 'Plants wilt in daytime and remain stunted'], ['Acidic wet soil and repeated brassica cropping'], ['Remove affected roots and avoid moving contaminated soil'], ['Rotate away from brassicas, improve drainage and use tolerant varieties where available']],
                    ['Diamondback moth', 'Plutella xylostella larvae feed on cabbage leaves.', ['Small green larvae on leaf undersides', 'Window-pane patches and irregular holes'], ['Warm weather, continuous brassica crops and repeated use of broad-spectrum sprays'], ['Hand-pick larvae and conserve parasitoids; ask the MAO about local thresholds'], ['Rotate crops, remove residues and use insect-proof nursery netting']],
                ],
            ],
            'Onion' => [
                'scientific_name' => 'Allium cepa', 'description' => 'Bulb vegetable.',
                'conditions' => [
                    ['Purple blotch', 'Alternaria porri causes leaf and scape lesions.', ['Small water-soaked spots that enlarge into purple lesions with yellow halos', 'Leaf tips may dry back'], ['Warm humid weather, prolonged leaf wetness and dense planting'], ['Remove infected leaves and avoid overhead irrigation'], ['Use crop rotation, clean seed and spacing that improves airflow']],
                    ['Onion downy mildew', 'Peronospora destructor infects onion leaves.', ['Pale elongated patches on leaves', 'Grey-violet growth on lesions in humid mornings', 'Leaves yellow and collapse'], ['Cool humid nights, dew and prolonged leaf wetness'], ['Remove severely affected leaves and improve airflow'], ['Use healthy planting material and avoid wetting foliage late in the day']],
                    ['Onion thrips', 'Thrips tabaci rasp leaves and remove plant sap.', ['Silvery streaks and scarring on leaves', 'Tiny slender insects between leaf folds', 'Leaf tips may dry'], ['Hot dry weather and dusty field conditions'], ['Use water sprays or reflective mulch where practical and conserve predators'], ['Keep plants adequately watered and remove volunteer alliums']],
                ],
            ],
            'Ampalaya' => [
                'scientific_name' => 'Momordica charantia', 'description' => 'Bitter gourd, a tropical cucurbit vegetable.',
                'conditions' => [
                    ['Downy mildew', 'Pseudoperonospora cubensis infects cucurbit leaves.', ['Angular yellow patches limited by leaf veins', 'Grey-purple growth on leaf undersides in humid weather'], ['Warm humid weather, rain and long leaf wetness'], ['Remove badly affected leaves and improve trellis airflow'], ['Use wider spacing, avoid overhead irrigation and rotate cucurbit crops']],
                    ['Powdery mildew', 'Podosphaera and related fungi cause powdery mildew.', ['White powdery patches on upper or lower leaf surfaces', 'Leaves yellow and dry as infection spreads'], ['Warm days, humid nights and crowded vines'], ['Remove severely affected leaves and maintain airflow'], ['Train vines on trellises, rotate crops and avoid excess nitrogen']],
                    ['Melon fruit fly', 'Zeugodacus species larvae develop inside cucurbit fruits.', ['Small punctures or soft spots on fruit', 'Internal tunnels and decay; larvae may be present'], ['Warm rainy periods, fallen fruit and nearby cucurbit hosts'], ['Collect and destroy infested and fallen fruit; use bait-trap advice from the MAO'], ['Bag young fruits where practical and maintain field sanitation']],
                ],
            ],
            'Stringbeans' => [
                'scientific_name' => 'Vigna unguiculata subsp. sesquipedalis', 'description' => 'Yardlong bean / sitaw.',
                'conditions' => [
                    ['Bean rust', 'Uromyces appendiculatus causes rust pustules on beans.', ['Small reddish-brown pustules on leaf undersides', 'Yellowing and leaf drop in severe cases'], ['Warm humid weather and prolonged leaf wetness'], ['Remove badly infected leaves and avoid handling wet vines'], ['Use resistant varieties where available, rotate crops and improve airflow']],
                    ['Bean anthracnose', 'Colletotrichum lindemuthianum causes lesions on beans.', ['Dark sunken lesions on pods and stems', 'Brown spots with dark margins on leaves'], ['Wet weather, contaminated seed and splashing rain'], ['Remove infected pods and avoid saving seed from affected plants'], ['Use clean seed, rotate crops and avoid overhead watering']],
                    ['Bean pod borer', 'Maruca vitrata larvae feed on flowers and bore into pods.', ['Webbed flowers and buds', 'Small holes and frass on pods; seeds may be eaten'], ['Warm humid weather, flowering weeds and overlapping legume crops'], ['Hand-pick webbed flowers and damaged pods; conserve parasitoids'], ['Rotate crops and remove crop residues after harvest']],
                ],
            ],
            'Cucumber' => [
                'scientific_name' => 'Cucumis sativus', 'description' => 'Cucurbit vegetable.',
                'conditions' => [
                    ['Cucumber downy mildew', 'Pseudoperonospora cubensis infects cucurbit leaves.', ['Angular yellow lesions bounded by veins', 'Grey-purple growth on leaf undersides during humid weather'], ['Wet humid weather and prolonged leaf wetness'], ['Remove affected leaves and improve airflow'], ['Use trellising, crop rotation and morning irrigation at the base']],
                    ['Cucumber powdery mildew', 'Podosphaera xanthii and related fungi cause powdery mildew.', ['White powdery patches on leaves and stems', 'Leaves yellow, curl and dry as disease advances'], ['Warm days, humid nights and dense canopy'], ['Remove badly infected leaves and maintain airflow'], ['Train vines, avoid excess nitrogen and rotate cucurbits']],
                    ['Cucumber fruit fly', 'Zeugodacus and Bactrocera species larvae tunnel inside fruit.', ['Puncture marks and soft spots on young fruit', 'Internal decay and larvae in cut fruit'], ['Warm humid conditions and infested fruit left in the field'], ['Collect and destroy infested fruit promptly'], ['Bag fruit where practical and maintain field sanitation']],
                ],
            ],
            'Watermelon' => [
                'scientific_name' => 'Citrullus lanatus', 'description' => 'Cucurbit fruit crop.',
                'conditions' => [
                    ['Watermelon anthracnose', 'Colletotrichum orbiculare causes leaf, stem and fruit lesions.', ['Dark angular leaf spots that may merge', 'Sunken dark lesions on fruit, sometimes with pink spore masses'], ['Warm rainy weather, infected residues and contaminated seed'], ['Remove infected fruit and crop residues; avoid working among wet vines'], ['Rotate crops, use clean seed and avoid overhead irrigation']],
                    ['Watermelon downy mildew', 'Pseudoperonospora cubensis infects leaves.', ['Angular yellow patches bounded by veins', 'Grey-purple growth on leaf undersides in humid conditions'], ['Warm wet weather and prolonged leaf wetness'], ['Remove affected leaves and improve air movement'], ['Use crop rotation and water at the base of plants']],
                    ['Watermelon fruit fly', 'Zeugodacus species larvae feed inside fruit.', ['Small punctures or soft spots on fruit', 'Internal tunnels and decay; larvae may be present'], ['Warm weather and infested fallen fruit'], ['Collect and destroy infested fruit'], ['Bag developing fruit where practical and keep the field clean']],
                ],
            ],
            'Pepper' => [
                'scientific_name' => 'Capsicum annuum', 'description' => 'Sweet and hot pepper crop.',
                'conditions' => [
                    ['Pepper anthracnose', 'Colletotrichum species cause fruit rot.', ['Sunken circular lesions on ripe or ripening fruit', 'Dark lesions may have concentric rings or salmon-colored spores'], ['Warm wet weather, infected seed and fruit wounds'], ['Remove infected fruit and avoid overhead watering'], ['Use clean seed, rotate crops and harvest carefully']],
                    ['Pepper bacterial wilt', 'Ralstonia solanacearum causes vascular wilt.', ['Sudden wilting while leaves may remain green', 'Brown vascular tissue inside lower stem'], ['Warm wet soil and contaminated water or transplants'], ['Remove affected plants and avoid moving soil from the patch'], ['Use clean transplants, rotate with non-host crops and improve drainage']],
                    ['Pepper thrips', 'Thrips species rasp leaves, flowers and fruit.', ['Silvery scarring and bronzing on leaves', 'Distorted young leaves or scarred fruit', 'Tiny slender insects in flowers'], ['Hot dry weather and nearby host weeds'], ['Remove heavily infested plant parts and conserve predatory insects'], ['Use clean transplants, manage weeds and monitor flowers regularly']],
                ],
            ],
            'Okra' => [
                'scientific_name' => 'Abelmoschus esculentus', 'description' => 'Warm-season vegetable crop.',
                'conditions' => [
                    ['Okra yellow vein mosaic', 'Begomovirus infection is spread by whiteflies.', ['Yellowing of veins that forms a network pattern', 'Leaves become smaller and plants are stunted', 'Fruits may be small and malformed'], ['Whitefly vectors and nearby infected host plants'], ['Remove severely infected plants and manage whiteflies with local IPM advice'], ['Use healthy seed, remove volunteer hosts and control weeds']],
                    ['Okra fruit and shoot borer', 'Earias species larvae bore into shoots and pods.', ['Drooping or wilted shoots with entry holes', 'Holes, frass and internal damage in pods'], ['Warm humid weather and infested crop residues'], ['Remove and destroy bored shoots and pods during scouting'], ['Rotate crops, remove residues and monitor plants from early growth']],
                    ['Okra aphid', 'Aphis gossypii and related aphids suck sap from tender growth.', ['Colonies of small soft-bodied insects on shoot tips and leaf undersides', 'Curled leaves and sticky honeydew'], ['Tender flush, warm weather and excessive nitrogen'], ['Wash small colonies off plants and conserve lady beetles and other predators'], ['Avoid excess nitrogen and remove weed hosts']],
                ],
            ],
            'Avocado' => [
                'scientific_name' => 'Persea americana', 'description' => 'Tropical fruit tree.',
                'conditions' => [
                    ['Avocado anthracnose', 'Colletotrichum species cause fruit decay.', ['Dark sunken spots on ripening fruit', 'Lesions may coalesce and develop orange-pink spore masses'], ['Warm humid weather, fruit injury and poor postharvest sanitation'], ['Remove infected fruit and handle harvest carefully'], ['Prune for airflow and keep harvest containers clean']],
                    ['Avocado root rot', 'Phytophthora cinnamomi damages feeder roots.', ['Sparse canopy and small pale leaves', 'Branch dieback and poor growth', 'Fine roots are dark and decayed'], ['Poor drainage, waterlogged soil and movement of infested soil'], ['Improve drainage and avoid moving soil from affected trees; seek local diagnosis'], ['Plant on well-drained sites and use clean nursery stock']],
                ],
            ],
            'Grapes' => [
                'scientific_name' => 'Vitis vinifera', 'description' => 'Fruit vine crop.',
                'conditions' => [
                    ['Grape downy mildew', 'Plasmopara viticola infects grape leaves and clusters.', ['Yellow oil spots on upper leaf surfaces', 'White downy growth on leaf undersides in humid weather', 'Berries may brown and shrivel'], ['Warm rainy weather and prolonged leaf wetness'], ['Remove affected leaves and improve canopy airflow'], ['Train and prune vines for airflow and avoid overhead irrigation']],
                    ['Grape powdery mildew', 'Erysiphe necator infects leaves, shoots and berries.', ['White-grey powdery growth on leaves and berries', 'Infected berries may crack'], ['Warm humid weather and shaded dense canopies'], ['Remove badly infected plant parts and improve airflow'], ['Prune and train vines to reduce dense shade']],
                    ['Grape fruit fly', 'Fruit fly larvae can develop in damaged or ripening berries.', ['Soft or leaking berries and small puncture marks', 'Larvae may be visible in fruit'], ['Ripe fruit left on vines and poor sanitation'], ['Remove damaged clusters and fallen berries'], ['Harvest promptly and keep the vineyard floor clean']],
                ],
            ],
            'Coconut' => [
                'scientific_name' => 'Cocos nucifera', 'description' => 'Tropical palm and perennial crop.',
                'conditions' => [
                    ['Coconut rhinoceros beetle', 'Oryctes rhinoceros adults bore into the crown and feed on unopened fronds.', ['V-shaped cuts in newly opened fronds', 'Holes and chewed fiber at the crown', 'Severely damaged crowns may die'], ['Breeding in decaying logs, manure and unmanaged organic piles'], ['Inspect and destroy beetles and breeding sites where safe and practical'], ['Remove or properly manage decaying breeding material and monitor young palms']],
                    ['Coconut bud rot', 'Phytophthora palmivora can rot the growing bud.', ['Water-soaked brown tissue in the crown', 'Young spear leaves collapse or pull out easily', 'Foul smell may occur in advanced rot'], ['Prolonged rain, high humidity and poor drainage'], ['Keep tools clean and seek MAO confirmation before removing a palm'], ['Maintain drainage and avoid injuring the crown']],
                ],
            ],
            'Durian' => [
                'scientific_name' => 'Durio zibethinus', 'description' => 'Tropical fruit tree.',
                'conditions' => [
                    ['Durian Phytophthora canker', 'Phytophthora palmivora causes trunk, branch and fruit infections.', ['Bleeding dark lesions on trunk or branches', 'Yellowing canopy and dieback above lesions', 'Fruit may develop brown rot'], ['Warm wet weather, waterlogging and wounds'], ['Improve drainage and seek local confirmation before pruning large branches'], ['Use clean planting material, avoid trunk injury and keep water from ponding around trees']],
                    ['Durian fruit borer', 'Conogethes punctiferalis larvae bore into flowers and fruits.', ['Entry holes and frass on fruit', 'Internal feeding damage and premature fruit drop'], ['Warm weather and continuous fruiting hosts'], ['Remove and destroy bored fruits during regular scouting'], ['Bag developing fruit where practical and maintain orchard sanitation']],
                ],
            ],
            'Jackfruit' => [
                'scientific_name' => 'Artocarpus heterophyllus', 'description' => 'Tropical fruit tree.',
                'conditions' => [
                    ['Jackfruit fruit borer', 'Glyphodes caesalis larvae feed on flowers and developing fruits.', ['Webbing and frass on young fruit', 'Bore holes and internal feeding damage'], ['Warm humid weather and uncollected infested fruit'], ['Remove and destroy infested fruits and webbed plant parts'], ['Bag fruits where practical and keep the tree canopy and orchard floor clean']],
                    ['Jackfruit fruit rot', 'Several fungi can cause postharvest fruit rot.', ['Soft, water-soaked brown areas that spread on the fruit', 'White or grey fungal growth may develop in humid storage'], ['Fruit wounds, warm humid storage and poor sanitation'], ['Remove rotting fruit and clean harvest tools and storage containers'], ['Harvest carefully and keep fruit dry, shaded and well ventilated']],
                ],
            ],
            'Cassava' => [
                'scientific_name' => 'Manihot esculenta', 'description' => 'Tropical root crop.',
                'conditions' => [
                    ['Cassava mosaic disease', 'Cassava mosaic begomoviruses are spread by whiteflies and infected cuttings.', ['Mosaic yellow-green patterns on leaves', 'Leaf distortion and reduced plant growth'], ['Infected planting stems and whitefly vectors'], ['Remove severely affected plants and do not use their stems for propagation'], ['Plant clean cuttings and control volunteer cassava and weed hosts']],
                    ['Cassava bacterial blight', 'Xanthomonas phaseoli pv. manihotis causes bacterial leaf and stem infection.', ['Angular water-soaked leaf spots that turn brown', 'Leaf blight, wilting and stem cankers'], ['Warm wet weather, infected cuttings and wounds'], ['Remove infected plants and sanitize tools'], ['Use clean planting stems and rotate crops']],
                ],
            ],
            'Ginger' => [
                'scientific_name' => 'Zingiber officinale', 'description' => 'Tropical rhizome spice crop.',
                'conditions' => [
                    ['Ginger bacterial wilt', 'Ralstonia solanacearum causes bacterial wilt and rhizome decay.', ['Leaves yellow and wilt from lower leaves upward', 'Water-soaked stem base and soft discolored rhizome', 'Bacterial streaming may appear from cut tissue in water'], ['Warm wet soil, poor drainage and infected seed rhizomes'], ['Remove affected clumps and avoid moving soil or water from the patch'], ['Plant healthy seed rhizomes, rotate crops and improve drainage']],
                    ['Ginger rhizome rot', 'Pythium and related soilborne pathogens rot ginger rhizomes.', ['Yellowing and wilting shoots', 'Soft, water-soaked rhizomes with brown tissue'], ['Waterlogging, infected seed rhizomes and contaminated soil'], ['Remove rotting clumps and improve drainage'], ['Use clean seed rhizomes and plant on raised, well-drained beds']],
                ],
            ],
            'Garlic' => [
                'scientific_name' => 'Allium sativum', 'description' => 'Bulb crop and culinary spice.',
                'conditions' => [
                    ['Garlic purple blotch', 'Alternaria porri causes leaf lesions on garlic and other Allium crops.', ['Small water-soaked lesions that enlarge with purple centers and yellow halos', 'Leaf tips may dry and die back'], ['Warm humid weather and prolonged leaf wetness'], ['Remove infected leaves and crop debris'], ['Use clean cloves, rotate crops and avoid overhead irrigation']],
                    ['Garlic thrips', 'Thrips tabaci rasp leaves and suck plant sap.', ['Silvery streaks and scarring on leaves', 'Tiny slender insects hidden between leaves', 'Leaf tips may dry'], ['Hot dry weather and dusty field conditions'], ['Monitor leaf folds and conserve predatory insects'], ['Keep plants adequately watered and remove volunteer alliums']],
                ],
            ],
            'Carrot' => [
                'scientific_name' => 'Daucus carota subsp. sativus', 'description' => 'Cool-season root vegetable.',
                'conditions' => [
                    ['Carrot leaf blight', 'Alternaria and Cercospora species cause leaf blight.', ['Brown or black leaf spots that enlarge', 'Leaf edges yellow and foliage may collapse'], ['Humid weather, prolonged leaf wetness and infected residues'], ['Remove heavily infected foliage and avoid wetting leaves late in the day'], ['Use clean seed, rotate crops and maintain airflow']],
                    ['Carrot root-knot nematode', 'Meloidogyne species damage roots and reduce water and nutrient uptake.', ['Forked, knotted or galled roots', 'Patchy stunting and yellowing above ground'], ['Infested soil and continuous susceptible crops'], ['Remove severely damaged roots and avoid moving infested soil'], ['Rotate with non-host crops and use clean planting areas']],
                ],
            ],
            'Lettuce' => [
                'scientific_name' => 'Lactuca sativa', 'description' => 'Cool-season leafy vegetable.',
                'conditions' => [
                    ['Lettuce downy mildew', 'Bremia lactucae infects lettuce leaves.', ['Pale yellow angular spots on upper leaf surface', 'White downy growth on undersides in humid conditions'], ['Cool humid nights, dense planting and prolonged leaf wetness'], ['Remove affected leaves and improve ventilation'], ['Use healthy seed and seedlings, provide spacing and water early in the day']],
                    ['Lettuce bottom rot', 'Rhizoctonia solani infects lower leaves touching moist soil.', ['Brown, soft lesions on lower leaves near the soil line', 'Rot may spread into the head'], ['Warm wet soil, poor airflow and leaves resting on soil'], ['Remove rotting leaves and improve drainage'], ['Use raised beds, spacing and mulch to reduce soil contact']],
                ],
            ],
        ];
    }
}
