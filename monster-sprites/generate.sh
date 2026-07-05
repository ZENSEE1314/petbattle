#!/usr/bin/env bash
# Monster Meadow RPG — art pack generator.
# Generates 50 evolution sheets (5 stages each) with Nano Banana via the
# Gemini CLI nanobanana extension, then slices them into 250 sprites named
# m{species}_s{stage}.png — exactly what virtual-pet-rpg.html auto-detects.
#
# Requirements:
#   - gemini CLI with the nanobanana extension installed
#   - GEMINI_API_KEY with IMAGE quota (needs billing enabled on the key's
#     Google AI Studio project — free tier has limit 0 for image models)
# Optional (Nano Banana 2 / higher quality):
#   export NANOBANANA_MODEL=gemini-3-pro-image-preview
set -u
cd "$(dirname "$0")"
mkdir -p sheets nanobanana-output
export NANOBANANA_API_KEY="${NANOBANANA_API_KEY:-$GEMINI_API_KEY}"

# index must match the MONSTERS array order in virtual-pet-rpg.html
SPECIES=(
"Chickle|fluffy yellow baby chick fused with ladybug traits: red spotted wing shells and tiny antennae"
"Flutter|caterpillar-striped kitten fused with butterfly traits: rainbow gradient wings"
"Pupkin|round puppy fused with rhinoceros beetle traits: tiny horn and glossy shell back"
"Kitzy|soft kitten fused with moth traits: fuzzy antennae and dusty patterned wings"
"Squeak|little mouse fused with honeybee traits: yellow-black stripes and small clear wings"
"Bunbop|chubby bunny fused with dragonfly traits: iridescent double wings and big sparkly eyes"
"Foxie|fox cub fused with firefly traits: glowing lantern tail tip"
"Beary|teddy bear cub fused with bumblebee traits: fuzzy stripes and stubby wings"
"Pandette|panda cub fused with snail traits: swirly candy-colored shell backpack"
"Tadpo|round tadpole-frog fused with water strider traits: long elegant skating legs"
"Ducky|yellow duckling fused with damselfly traits: slim shimmering blue wings"
"Owlet|baby owl fused with luna moth traits: pale green feathered moth wings"
"Piggle|pink piglet fused with scarab beetle traits: emerald jewel shell"
"Moocho|spotted calf fused with ladybug traits: red dotted wing shell on its back"
"Lamby|cloud-soft lamb fused with silkmoth traits: silky cocoon wool and feather antennae"
"Trotty|tiny pony fused with monarch butterfly traits: orange wing-shaped mane"
"Slithy|friendly little worm-snake fused with glowworm traits: glowing rainbow segments"
"Shelly|smiling snail-turtle fused with pillbug traits: armored spiral rolling shell"
"Lizzy|gecko hatchling fused with stag beetle traits: antler-like mandible horns"
"Inky|baby squid fused with firefly traits: glowing tentacle tips like fairy lights"
"Crabby|little crab fused with ant traits: strong tiny legs and bent antennae"
"Puffy|round pufferfish fused with bumblebee traits: striped fuzzy body and soft spikes"
"Finny|dolphin calf fused with dragonfly traits: glassy fin-wings"
"Sealy|seal pup fused with firefly traits: glowing whiskers and belly light"
"Buzzby|cheeky hamster fused with cricket traits: spring jumper legs and antennae"
"Batsy|bat pup fused with moth traits: dusty feathered wings and fluffy collar"
"Pengu|penguin chick fused with diving beetle traits: glossy shell coat"
"Flamby|flamingo chick fused with butterfly traits: pink petal-shaped wings"
"Parry|parrot chick fused with praying mantis traits: leafy green arm blades"
"Camey|baby llama fused with caterpillar traits: fuzzy segmented rainbow body"
"Ziggy|zebra foal fused with hornet traits: bold stripes and tiny buzzing wings"
"Ellie|elephant calf fused with rhinoceros beetle traits: horn and armor shell plates"
"Giraffy|giraffe calf fused with stick insect traits: long slender limbs with leafy patches"
"Roo|kangaroo joey fused with grasshopper traits: mega spring hop legs"
"Koaly|koala cub fused with cicada traits: translucent wings, hugging a branch"
"Sloou|baby sloth fused with luna moth traits: dreamy slow pastel wings"
"Monky|baby monkey fused with cricket traits: springy legs and curly antenna tail"
"Hedgy|hedgehog fused with pillbug traits: rolling armor plate spikes"
"Otty|otter pup fused with mayfly traits: delicate twin tail streamers and lace wings"
"Skunky|raccoon-skunk kit fused with firefly traits: glowing striped tail"
"Ghosty|translucent ghost kitten fused with moth traits: spectral glowing wings"
"Sparky|electric blue lizard fused with lightning bug traits: crackling spark bulbs"
"Droplet|water axolotl fused with pond skater traits: droplet antennae and ripple feet"
"Leafling|leaf chameleon fused with leaf insect traits: body made of living leaves"
"Flamey|fire fox spirit fused with ember firefly traits: flame-tipped wings"
"Rocky|rock tortoise fused with jewel beetle traits: crystal geode shell"
"Cloudy|cloud lamb fused with butterfly traits: cloud-puff wings and rain sparkles"
"Starly|star bunny fused with firefly traits: constellation freckles that glow"
"Moonpie|moon owl fused with luna moth traits: crescent moon wings"
"Gemmy|crystal deer fawn fused with jewel beetle traits: gemstone antlers and shell"
)

STYLE="wide 16:9 landscape cute cartoon monster evolution sprite sheet: exactly 5 versions of the SAME character in one horizontal row, 5 equal columns, evolving left to right: tiny adorable baby, young evolved form, bigger more detailed form, majestic powerful form, ultimate primal form with glowing aura. Chunky anime chibi style, thick black outlines, vibrant colors. Background: dark deep space with glowing neon purple and cyan grid lights. No text, no panel borders."

fails=0
for i in "${!SPECIES[@]}"; do
  out="sheets/m${i}.png"
  if [ -f "$out" ]; then echo "[$i] exists — skipping"; continue; fi
  name="${SPECIES[$i]%%|*}"
  desc="${SPECIES[$i]#*|}"
  echo "[$i/49] generating ${name}…"
  gemini --yolo -m gemini-2.5-flash "/generate '${STYLE} Character named ${name}: ${desc}.'" >/dev/null 2>&1
  newest=$(ls -t nanobanana-output/*.png 2>/dev/null | head -1)
  if [ -n "${newest:-}" ]; then
    mv "$newest" "$out"
    echo "[$i] saved ${out}"
  else
    echo "[$i] FAILED ${name} (no image produced — check quota)"
    fails=$((fails + 1))
    if [ "$fails" -ge 3 ]; then echo "3 failures in a row — aborting. Fix quota and re-run."; exit 1; fi
  fi
  sleep 5   # gentle pacing for rate limits
done

echo "Slicing sheets into individual sprites…"
powershell -NoProfile -ExecutionPolicy Bypass -File "./slice.ps1"
echo "Done! Sprites are m{species}_s{0..4}.png — the game picks them up automatically."
