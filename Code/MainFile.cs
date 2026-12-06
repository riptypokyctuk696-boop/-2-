using System.Reflection;
using BaseLib.Patches.Localization;
using Godot;
using HarmonyLib;
using MegaCrit.Sts2.Core.Modding;

namespace ChaosMod.Code;

[ModInitializer(nameof(Initialize))]
public partial class MainFile : Node
{
    public const string ModId = "ChaosMod";
    public static void Initialize()
    {
        DefaultLoc.Set(ModId, "eng");
        new Harmony(ModId).PatchAll(Assembly.GetExecutingAssembly());
    }
}
