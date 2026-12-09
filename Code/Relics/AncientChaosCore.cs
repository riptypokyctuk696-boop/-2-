using BaseLib.Abstracts;
using BaseLib.Utils;
using MegaCrit.Sts2.Core.Models.RelicPools;
using MegaCrit.Sts2.Core.Combat;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.Entities.Relics;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Models.Orbs;
using MegaCrit.Sts2.Core.Rooms;

namespace ChaosMod.Code.Relics;

// Upgrade target for Touch of Orobas. Replaces ChaosCore, never coexists with it.
[Pool(typeof(FoolRelicPool))]
public sealed class AncientChaosCore : CustomRelicModel
{
    // Vanilla upgraded starter relics retain Starter rarity.
    public override RelicRarity Rarity => RelicRarity.Starter;
    public override bool SpawnsPets => true;

    // Reuse the normal ChaosCore icon until upgraded art is available.
    public override string PackedIconPath => "res://ChaosMod/images/relic_core.png";
    protected override string PackedIconOutlinePath => "res://ChaosMod/images/relic_core.png";
    protected override string BigIconPath => "res://ChaosMod/images/relic_core_big.png";

    public override async Task AfterCombatVictory(CombatRoom room)
    {
        if (Owner.Creature.IsDead) return;
        Flash();
        await CreatureCmd.Heal(Owner.Creature, 3m);
    }

    public override decimal ModifyHandDraw(Player player, decimal count)
    {
        if (player == Owner && Owner.PlayerCombatState.TurnNumber <= 1)
            return count + 2m;
        return count;
    }

    public override async Task AfterRoomEntered(AbstractRoom room)
    {
        if (room is CombatRoom)
        {
            Flash();
            await PlayerCmd.GainStars(4m, Owner);
        }
    }

    public override async Task BeforeCombatStart()
    {
        await OrbCmd.AddSlots(Owner, 3);
        // Exactly one summon per combat, not one per turn.
        await OstyCmd.Summon(new ThrowingPlayerChoiceContext(), Owner, 6m, this);
    }

    public override async Task BeforeSideTurnStart(
        PlayerChoiceContext choiceContext, CombatSide side,
        IReadOnlyList<Creature> participants, ICombatState combatState)
    {
        if (Owner.PlayerCombatState.TurnNumber <= 1 && participants.Contains(Owner.Creature))
        {
            Flash();
            await OrbCmd.Channel<LightningOrb>(new BlockingPlayerChoiceContext(), Owner);
            await OrbCmd.Channel<LightningOrb>(new BlockingPlayerChoiceContext(), Owner);
        }
    }
}
