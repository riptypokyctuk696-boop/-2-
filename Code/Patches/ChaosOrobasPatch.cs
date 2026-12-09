using ChaosMod.Code.Relics;
using HarmonyLib;
using MegaCrit.Sts2.Core.Models;
using MegaCrit.Sts2.Core.Models.Relics;

namespace ChaosMod.Code.Patches;

// Vanilla TouchOfOrobas only knows the game's built-in starter relic upgrades.
// An unknown starter relic otherwise upgrades to Circlet. Intercept only ChaosCore;
// preserve the original lookup for all other starter relics and other mods.
[HarmonyPatch(typeof(TouchOfOrobas), nameof(TouchOfOrobas.GetUpgradedStarterRelic))]
internal static class ChaosOrobasPatch
{
    private static bool Prefix(RelicModel starterRelic, ref RelicModel __result)
    {
        if (starterRelic.Id != ModelDb.Relic<ChaosCore>().Id)
            return true;

        // Return the registered model template, like vanilla. On pickup the
        // game converts it to a mutable relic and calls RelicCmd.Replace.
        __result = ModelDb.Relic<AncientChaosCore>();
        return false;
    }
}
