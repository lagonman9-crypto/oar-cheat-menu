// Runs without a window when the game starts (see menu/main.lua). Lives in the OARCheatMenu mod folder.
// Writes what happened to Scripts\update.txt, which the menu shows.
using System;
using System.IO;
using System.Reflection;
using System.Text.RegularExpressions;
using System.Threading;

[assembly: AssemblyTitle("One-armed robber cheat menu updater")]
[assembly: AssemblyProduct("One-armed robber cheat menu")]
[assembly: AssemblyVersion("1.0.0.0")]

static class Updater
{
    static void Main()
    {
        bool first;
        using (new Mutex(true, "OARCheatMenuUpdater", out first))
        {
            if (!first) return;
            var mod = Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location);
            var scripts = Path.Combine(mod, "Scripts");
            if (!File.Exists(Path.Combine(scripts, "main.lua"))) return; // not in its folder: do nothing
            string said;
            try
            {
                var old = Path.Combine(mod, "Updater.exe.old");
                if (File.Exists(old)) File.Delete(old);
                var settings = Path.Combine(scripts, "settings.txt");
                if (File.Exists(settings) && Regex.IsMatch(File.ReadAllText(settings), @"^\s*autoUpdate\s*=\s*false", RegexOptions.Multiline)) said = "off";
                else said = "version = " + Online.Update(mod);
            }
            catch (Exception e) { said = "failed = " + e.Message; }
            try { File.WriteAllText(Path.Combine(scripts, "update.txt"), said + "\r\n"); } catch { }
        }
    }
}
