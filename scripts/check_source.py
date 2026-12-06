#!/usr/bin/env python3
"""Offline specifications check for ChaosMod v0.3.0; not a replacement for C# build or gameplay tests."""
from pathlib import Path
import json
import sys

ROOT = Path(__file__).resolve().parents[1]
errors = []

def check(ok, label):
    if not ok:
        errors.append(label)

def read(path):
    return (ROOT / path).read_text(encoding='utf-8-sig')

attack = read('Code/Cards/MixedAttack.cs')
defense = read('Code/Cards/MixedDefense.cs')
core = read('Code/Relics/ChaosCore.cs')
fool = read('Code/Patches/FoolChaosPatches.cs')
manifest = json.loads(read('ChaosMod.json'))
cn_cards = json.loads(read('ChaosMod/localization/zhs/cards.json'))
cn_relics = json.loads(read('ChaosMod/localization/zhs/relics.json'))
en_cards = json.loads(read('ChaosMod/localization/eng/cards.json'))
en_relics = json.loads(read('ChaosMod/localization/eng/relics.json'))

check(manifest.get('version') == 'v0.3.0', 'Manifest version must be v0.3.0')
check(manifest.get('id') == 'ChaosMod', 'Keep mod ID ChaosMod for in-place upgrade')
check('new DamageVar(8m, ValueProp.Move)' in attack, 'Mixed Attack base damage 8')
check('DynamicVars.Damage.UpgradeValueBy(2m)' in attack, 'Mixed Attack upgrades to 10')
check('Owner.Osty.CurrentHp;' in attack and '/ 2m' not in attack, 'Osty deals full current HP')
check('OrbCmd.EvokeLast(choiceContext, Owner)' in attack, 'Evoke rightmost orb')
check('DynamicVars["Debuff"].UpgradeValueBy(1m)' in attack, 'Upgrade increases both debuffs')
check('new BlockVar(10m, ValueProp.Move)' in defense, 'Mixed Defense base block 10')
check('DynamicVars.Block.UpgradeValueBy(2m)' in defense, 'Mixed Defense upgrades to 12 block')
check('new SummonVar(3m)' in defense and 'DynamicVars.Summon.UpgradeValueBy(2m)' in defense, 'Summon 3 / 5')
check('Channel<LightningOrb>' in defense and 'FromOrb<LightningOrb>' in defense, 'Mixed Defense channels Lightning / hover')
check('FrostOrb' not in defense, 'Mixed Defense must not channel Frost')
check('CreatureCmd.Heal(Owner.Creature, 2m)' in core, 'Heal 2 per victory')
check('OstyCmd.Summon(new ThrowingPlayerChoiceContext(), Owner, 5m, this)' in core, 'Summon 5 once at combat start')
check(core.count('OstyCmd.Summon(') == 1, 'Relic must summon exactly once in source')
check('AfterEnergyResetLate' not in core, 'No automatic per-turn summon')
check('BeforeCombatStart()' in core, 'Combat start hook remains')
check('GainStars(2m, Owner)' in core and 'OrbCmd.AddSlots(Owner, 2)' in core, '2 Stars and 2 Orb slots')
check('Channel<LightningOrb>' in core, 'Initial Lightning orb')
check('ModifyHandDraw' in core and 'return count + 1m;' in core, 'Extra opening hand draw')
check('typeof(Fool), nameof(Fool.StartingDeck)' in fool, 'Patch native Fool starting deck')
check('typeof(FoolCardPool), "GenerateAllCards"' in fool, 'Patch native Fool reward pool')
check('ModelDb.CardPool<ColorlessCardPool>()' not in fool, 'Colorless must not appear in Fool mixed reward pool')
for klass in ['Ironclad', 'Silent', 'Defect', 'Necrobinder', 'Regent']:
    check(f'ModelDb.CardPool<{klass}CardPool>()' in fool, f'{klass} card pool present')
    check(f'ModelDb.Card<Strike{klass}>()' in fool, f'{klass} starting Strike present')
    check(f'ModelDb.Card<Defend{klass}>()' in fool, f'{klass} starting Defend present')
check('ModelDb.Card<MixedAttack>()' in fool and 'ModelDb.Card<MixedDefense>()' in fool, 'Both custom cards are starters')
check('ModelDb.Relic<ChaosCore>()' in fool, 'Chaos Core is starter relic')
check('__result = 73' in fool, 'Fool starting HP is 73')
for locale, cards, relics in [('zhs', cn_cards, cn_relics), ('eng', en_cards, en_relics)]:
    check('CHAOSMOD-MIXED_ATTACK.description' in cards, f'{locale} attack localization')
    check('CHAOSMOD-MIXED_DEFENSE.description' in cards, f'{locale} defense localization')
    check('CHAOSMOD-CHAOS_CORE.description' in relics, f'{locale} relic localization')
check('当前生命值的伤害' in cn_cards['CHAOSMOD-MIXED_ATTACK.description'], 'CN attack uses full current HP')
check('闪电' in cn_cards['CHAOSMOD-MIXED_DEFENSE.description'], 'CN defense uses Lightning')
check('回复2点生命值' in cn_relics['CHAOSMOD-CHAOS_CORE.description'], 'CN relic heal is 2')
check('召唤5' in cn_relics['CHAOSMOD-CHAOS_CORE.description'], 'CN relic summons 5 at combat start')
check('current HP' in en_cards['CHAOSMOD-MIXED_ATTACK.description'], 'EN attack uses current HP')
check('Lightning' in en_cards['CHAOSMOD-MIXED_DEFENSE.description'], 'EN defense uses Lightning')
check('heal 2 HP' in en_relics['CHAOSMOD-CHAOS_CORE.description'], 'EN relic heals 2 HP')
check((ROOT / 'docs/INSTALL_zh-CN.md').exists(), 'Installation tutorial exists')
check((ROOT / 'publish-to-github.ps1').exists(), 'GitHub publish script exists')

if errors:
    for err in errors:
        print('FAIL:',err)
    sys.exit(1)
print('PASS: ChaosMod v0.3.0 source / localization / metadata / docs checks')
print('NOTE: C# compilation, .pck export, shop/colorless behavior and actual SpireAdvisor autoplay require Windows/game tests.')
