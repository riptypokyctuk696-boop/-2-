#!/usr/bin/env python3
"""Static checks for the Orobas upgrade patch. Not a substitute for game testing."""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
read = lambda p: (root / p).read_text(encoding="utf-8-sig")
base = read("Code/Relics/ChaosCore.cs")
upgrade = read("Code/Relics/AncientChaosCore.cs")
patch = read("Code/Patches/ChaosOrobasPatch.cs")
checks = {
    "normal relic unchanged": "CreatureCmd.Heal(Owner.Creature, 2m)" in base,
    "heal 3": "CreatureCmd.Heal(Owner.Creature, 3m)" in upgrade,
    "extra draw 2": "return count + 2m;" in upgrade,
    "summon 6": "OstyCmd.Summon(new ThrowingPlayerChoiceContext(), Owner, 6m, this)" in upgrade and upgrade.count("OstyCmd.Summon(") == 1,
    "stars 4": "GainStars(4m, Owner)" in upgrade,
    "slots 3": "OrbCmd.AddSlots(Owner, 3)" in upgrade,
    "lightning 2": upgrade.count("Channel<LightningOrb>(") == 2,
    "lightning first turn": "TurnNumber <= 1" in upgrade,
    "orobas mapping": "GetUpgradedStarterRelic" in patch and "ModelDb.Relic<AncientChaosCore>()" in patch,
    "vanilla fallthrough": "return true;" in patch and "return false;" in patch,
}
for lang in ("zhs","eng"):
    values = json.loads(read(f"ChaosMod/localization/{lang}/relics.json"))
    for label in ("title","description","flavor"):
        checks[f"{lang} {label}"] = f"CHAOSMOD-ANCIENT_CHAOS_CORE.{label}" in values
for name, ok in checks.items():
    print(("PASS" if ok else "FAIL") + ": " + name)
if not all(checks.values()):
    raise SystemExit(1)
print("Static checks passed; compile and gameplay verification still required.")
