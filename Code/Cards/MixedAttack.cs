using BaseLib.Abstracts;
using BaseLib.Utils;
using MegaCrit.Sts2.Core.Models.CardPools;
using MegaCrit.Sts2.Core.Commands;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.HoverTips;
using MegaCrit.Sts2.Core.Localization.DynamicVars;
using MegaCrit.Sts2.Core.Models.Monsters;
using MegaCrit.Sts2.Core.Models.Powers;
using MegaCrit.Sts2.Core.ValueProps;

namespace ChaosMod.Code.Cards;

[Pool(typeof(FoolCardPool))]
public sealed class MixedAttack() : CustomCardModel(2, CardType.Attack, CardRarity.Basic, TargetType.AnyEnemy)
{
    // There is no "Back" enum in v0.114 OrbEvokeType (only None/Front/All).
    // Actual effect is deliberately EvokeLast; keep metadata neutral rather than lie about "Front".
    public override OrbEvokeType OrbEvokeType => OrbEvokeType.None;
    protected override IEnumerable<DynamicVar> CanonicalVars =>
    [
        new DamageVar(8m, ValueProp.Move),
        new DynamicVar("Debuff", 1m)
    ];
    protected override IEnumerable<IHoverTip> ExtraHoverTips =>
    [
        HoverTipFactory.FromPower<WeakPower>(),
        HoverTipFactory.FromPower<VulnerablePower>(),
        HoverTipFactory.Static(StaticHoverTip.Evoke)
    ];

    public override string CustomPortraitPath => "res://ChaosMod/images/card_portraits/big/mixed_attack.png";
    public override string PortraitPath => "res://ChaosMod/images/card_portraits/mixed_attack.png";
    public override string BetaPortraitPath => PortraitPath;

    protected override async Task OnPlay(PlayerChoiceContext choiceContext, CardPlay play)
    {
        ArgumentNullException.ThrowIfNull(play.Target);
        await DamageCmd.Attack(DynamicVars.Damage.BaseValue)
            .FromCard(this).Targeting(play.Target)
            .WithAttackerAnim("Attack", Owner.Character.AttackAnimDelay)
            .Execute(choiceContext);

        int statusAmount = DynamicVars["Debuff"].IntValue;
        await PowerCmd.Apply<WeakPower>(choiceContext, play.Target, statusAmount, Owner.Creature, this);
        await PowerCmd.Apply<VulnerablePower>(choiceContext, play.Target, statusAmount, Owner.Creature, this);

        // Deal damage equal to Osty's CURRENT HP (not player HP or max HP).
        if (!Osty.CheckMissingWithAnim(Owner))
        {
            decimal ostyDamage = Owner.Osty.CurrentHp;
            if (ostyDamage > 0m)
            {
                await DamageCmd.Attack(ostyDamage)
                    .FromOsty(Owner.Osty, this)
                    .Targeting(play.Target)
                    .WithHitFx("vfx/vfx_attack_blunt", null, "blunt_attack.mp3")
                    .Execute(choiceContext);
            }
        }

        if (Owner.PlayerCombatState.OrbQueue.Orbs.Count > 0)
            await OrbCmd.EvokeLast(choiceContext, Owner);
    }

    protected override void OnUpgrade()
    {
        DynamicVars.Damage.UpgradeValueBy(2m);
        DynamicVars["Debuff"].UpgradeValueBy(1m);
    }
}
