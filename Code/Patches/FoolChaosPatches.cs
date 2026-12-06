using System.Collections.Generic;
using System.Linq;
using ChaosMod.Code.Cards;
using ChaosMod.Code.Relics;
using HarmonyLib;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Cards;
using MegaCrit.Sts2.Core.Models.CardPools;
using MegaCrit.Sts2.Core.Models.Characters;

namespace ChaosMod.Code.Patches;

// IMPORTANT: Never instantiate or register another CharacterModel here.
// The game must retain the *native* Fool object and the FOOL character ID.
// SpireAdvisor's character/model guard compares this identity, not the portrait or title.

[HarmonyPatch(typeof(Fool), nameof(Fool.StartingHp), MethodType.Getter)]
internal static class FoolStartingHpPatch
{
    private static bool Prefix(ref int __result)
    {
        __result = 73;
        return false;
    }
}

[HarmonyPatch(typeof(Fool), nameof(Fool.StartingDeck), MethodType.Getter)]
internal static class FoolStartingDeckPatch
{
    private static bool Prefix(ref IEnumerable<CardModel> __result)
    {
        // 5 original classes x (1 Strike + 1 Defend), plus our 2 hybrids = 12.
        __result =
        [
            ModelDb.Card<StrikeIronclad>(),
            ModelDb.Card<StrikeSilent>(),
            ModelDb.Card<StrikeDefect>(),
            ModelDb.Card<StrikeNecrobinder>(),
            ModelDb.Card<StrikeRegent>(),
            ModelDb.Card<DefendIronclad>(),
            ModelDb.Card<DefendSilent>(),
            ModelDb.Card<DefendDefect>(),
            ModelDb.Card<DefendNecrobinder>(),
            ModelDb.Card<DefendRegent>(),
            ModelDb.Card<MixedAttack>(),
            ModelDb.Card<MixedDefense>()
        ];
        return false;
    }
}

[HarmonyPatch(typeof(Fool), nameof(Fool.StartingRelics), MethodType.Getter)]
internal static class FoolStartingRelicsPatch
{
    private static bool Prefix(ref IReadOnlyList<RelicModel> __result)
    {
        __result = [ModelDb.Relic<ChaosCore>()];
        return false;
    }
}

// Native Fool.CardPool still returns FoolCardPool.  Replacing the card-generation
// content (rather than its card-pool ID) minimizes compatibility surprises.
// BaseLib subsequently adds our two [Pool(typeof(FoolCardPool))] Basic starter cards.
[HarmonyPatch(typeof(FoolCardPool), "GenerateAllCards")]
internal static class FoolCardRewardPoolPatch
{
    private static bool Prefix(ref CardModel[] __result)
    {
        CardPoolModel[] sourcePools =
        [
            ModelDb.CardPool<IroncladCardPool>(),
            ModelDb.CardPool<SilentCardPool>(),
            ModelDb.CardPool<DefectCardPool>(),
            ModelDb.CardPool<NecrobinderCardPool>(),
            ModelDb.CardPool<RegentCardPool>()
        ];
        __result = sourcePools.SelectMany(static p => p.AllCards)
            .Where(static c => c.Rarity is CardRarity.Common or CardRarity.Uncommon or CardRarity.Rare)
            .DistinctBy(static c => c.Id)
            .ToArray();
        return false;
    }
}

// Fool inherits this getter from CharacterModel, so patch the DECLARING base
// implementation and touch ONLY Fool.  Other five characters stay unaffected.
[HarmonyPatch(typeof(CharacterModel), nameof(CharacterModel.ShouldAlwaysShowStarCounter), MethodType.Getter)]
internal static class FoolStarCounterPatch
{
    private static void Postfix(CharacterModel __instance, ref bool __result)
    {
        if (__instance is Fool)
            __result = true;
    }
}
