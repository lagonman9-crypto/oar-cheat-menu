// Installs the One-armed robber cheat menu (and UE4SS, the mod loader it needs).
// Everything it needs is inside the exe, so it works offline. With internet it also gets the newest menu.
//
//   Setup.exe                          window
//   Setup.exe /install "C:\...\game"   no window, exit code 0 = done
//   Setup.exe /remove  "C:\...\game"
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyTitle("One-armed robber cheat menu setup")]
[assembly: AssemblyProduct("One-armed robber cheat menu")]
[assembly: AssemblyVersion("1.0.0.0")]

class Problem : Exception { public Problem(string m) : base(m) { } }

static class Core
{
    const string GameFolder = "One-armed robber", GameProcess = "OAR-Win64-Shipping", ModName = "OARCheatMenu";
    const string ModPrefix = @"ue4ss\Mods\" + ModName + @"\", MenuKey = ModPrefix + @"Scripts\menu.lua";
    const string ModsTxt = @"ue4ss\Mods\mods.txt", Dll = @"ue4ss\UE4SS.dll", Proxy = "dwmapi.dll";
    const string ListFile = @"ue4ss\installed-by-cheat-menu-setup.txt";

    static string Bin(string game) { return Path.Combine(game, @"OAR\Binaries\Win64"); }
    static string At(string game, string file) { return Path.Combine(Bin(game), file); }

    public static bool IsGame(string dir)
    {
        try { return !string.IsNullOrWhiteSpace(dir) && File.Exists(At(dir, GameProcess + ".exe")); }
        catch (ArgumentException) { return false; }
    }

    // ------------------------------------------------------------------ finding the game
    public static string Find()
    {
        var steam = new List<string>();
        foreach (var k in new[] { @"HKEY_CURRENT_USER\Software\Valve\Steam|SteamPath", @"HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Valve\Steam|InstallPath", @"HKEY_LOCAL_MACHINE\SOFTWARE\Valve\Steam|InstallPath" })
        {
            var p = k.Split('|');
            var v = Registry.GetValue(p[0], p[1], null) as string;
            if (!string.IsNullOrEmpty(v)) steam.Add(v.Replace('/', '\\'));
        }
        var libraries = new List<string>();
        foreach (var s in steam)
        {
            try
            {
                var vdf = Path.Combine(s, @"steamapps\libraryfolders.vdf");
                if (File.Exists(vdf))
                    foreach (Match m in Regex.Matches(File.ReadAllText(vdf), "\"path\"\\s+\"([^\"]+)\""))
                        libraries.Add(m.Groups[1].Value.Replace(@"\\", @"\"));
            }
            catch (IOException) { }
            catch (UnauthorizedAccessException) { }
            catch (ArgumentException) { }
        }
        libraries.AddRange(steam);
        foreach (var d in DriveInfo.GetDrives().Where(d => d.DriveType == DriveType.Fixed)) libraries.Add(Path.Combine(d.Name, "SteamLibrary"));
        foreach (var l in libraries)
        {
            string g;
            try { g = Path.Combine(l, @"steamapps\common\" + GameFolder); } catch (ArgumentException) { continue; }
            if (IsGame(g)) return Path.GetFullPath(g);
        }
        return null;
    }

    // ------------------------------------------------------------------ what's inside this exe
    static Dictionary<string, byte[]> Payload()
    {
        var files = new Dictionary<string, byte[]>(StringComparer.OrdinalIgnoreCase);
        using (var s = Assembly.GetExecutingAssembly().GetManifestResourceStream("payload.zip"))
        using (var z = new ZipArchive(s, ZipArchiveMode.Read))
            foreach (var e in z.Entries.Where(e => e.Name.Length > 0))
                using (var r = e.Open())
                using (var m = new MemoryStream()) { r.CopyTo(m); files[e.FullName.Replace('/', '\\')] = m.ToArray(); }
        return files;
    }

    public enum State { NotInstalled, Older, Same }

    public static State Check(string game)
    {
        if (new[] { MenuKey, ModPrefix + @"Scripts\main.lua", Proxy, Dll }.Any(f => !File.Exists(At(game, f)))) return State.NotInstalled;
        return Installed(game) < Online.MenuVersion(Payload()[MenuKey]) ? State.Older : State.Same;
    }

    // something of ours is there, even if parts are missing
    public static bool CanRemove(string game) { return Directory.Exists(At(game, ModPrefix)) || File.Exists(At(game, ListFile)); }

    public static Version Installed(string game) { var f = At(game, MenuKey); return File.Exists(f) ? Online.MenuVersion(File.ReadAllBytes(f)) : new Version(0, 0, 0); }

    static void CheckReady(string game)
    {
        if (!IsGame(game)) throw new Problem("That isn't the One-armed robber folder.\nIt should have a folder called OAR in it.");
        var exe = Path.GetFullPath(At(game, GameProcess + ".exe"));
        foreach (var p in Process.GetProcessesByName(GameProcess))
        {
            string path = null;
            try { path = p.MainModule.FileName; } catch { } // no access: assume it's this one
            if (path == null || string.Equals(path, exe, StringComparison.OrdinalIgnoreCase)) throw new Problem("Close the game first, then try again.");
        }
    }

    // ------------------------------------------------------------------ the list of UE4SS files this setup put there
    // Only those are ever replaced or removed. Anything else in there belongs to the player.
    static HashSet<string> ReadList(string game)
    {
        var f = At(game, ListFile);
        return new HashSet<string>(File.Exists(f) ? File.ReadAllLines(f).Where(l => l.Length > 0 && l[0] != '#' && !l.Contains("..") && !Path.IsPathRooted(l)) : new string[0], StringComparer.OrdinalIgnoreCase);
    }

    static void WriteList(string game, HashSet<string> list)
    {
        Files.Write(At(game, ListFile), Encoding.UTF8.GetBytes("# The cheat menu setup put these files here. Its Remove button takes them away again.\r\n" + string.Join("\r\n", list.OrderBy(x => x)) + "\r\n"));
    }

    // ------------------------------------------------------------------ install / update
    public static string Install(string game)
    {
        CheckReady(game);
        var files = Payload();
        var ours = ReadList(game);
        if (File.Exists(At(game, "UE4SS.dll")))
            throw new Problem("There's an old version of UE4SS in the game folder:\n" + Bin(game) + "\n\nRemove it first (UE4SS.dll and dwmapi.dll), then try again.");
        bool theirLoader = File.Exists(At(game, Dll)) && !ours.Contains(Dll);
        if (File.Exists(At(game, Proxy)) && !ours.Contains(Proxy) && !theirLoader && !Files.Same(At(game, Proxy), files[Proxy]))
            throw new Problem("Another mod is already using dwmapi.dll in the game folder, so I left everything alone.\n\nRemove that mod first, then try again.");

        // UE4SS: only files that are missing or that came from here. With someone's own UE4SS, only what's needed to start it.
        var todo = files.Keys.Where(f => !f.StartsWith(ModPrefix, StringComparison.OrdinalIgnoreCase) && f != ModsTxt)
                             .Where(f => ours.Contains(f) || !File.Exists(At(game, f)))
                             .Where(f => !theirLoader || f == Proxy || ours.Contains(f)).ToList();
        // a settings file someone has changed stays the way it is
        todo.RemoveAll(f => f.EndsWith(".ini") && File.Exists(At(game, f)));
        int before = ours.Count;
        foreach (var f in todo) ours.Add(f);
        if (!File.Exists(At(game, ModsTxt))) ours.Add(ModsTxt);
        if (ours.Count > before) WriteList(game, ours); // first, so a half-finished install can be repaired or removed

        bool hadMenu = File.Exists(At(game, MenuKey));
        bool newer = Installed(game) > Online.MenuVersion(files[MenuKey]); // it already updated itself past this setup
        foreach (var f in todo.Where(f => f != Proxy)) Files.Write(At(game, f), files[f]);
        foreach (var f in files.Keys.Where(f => f.StartsWith(ModPrefix, StringComparison.OrdinalIgnoreCase)))
            if (!newer || !File.Exists(At(game, f))) Files.Write(At(game, f), files[f]);
        SetListed(At(game, ModsTxt), true);
        if (todo.Contains(Proxy)) Files.Write(At(game, Proxy), files[Proxy]); // last: this is what switches it all on

        string note = "";
        try { Online.Update(At(game, ModPrefix)); }
        catch (Exception) { note = "\nI couldn't check GitHub for a newer one, it'll try again when you play."; }
        try { File.Delete(At(game, ModPrefix + @"Scripts\update.txt")); } catch { } // what the updater said last time is old news
        var v = "Done. Version " + Installed(game) + " is installed";
        return v + (hadMenu ? ", your settings were kept." : ". Start the game and press Insert.") + note;
    }

    // Turn our line in UE4SS's mod list on, or take it out. Every other byte stays as it is, whatever
    // alphabet the file was saved in: Latin-1 maps each byte to one character and back.
    static void SetListed(string modsTxt, bool on)
    {
        var raw = Encoding.GetEncoding(28591);
        var text = File.Exists(modsTxt) ? raw.GetString(File.ReadAllBytes(modsTxt)) : "";
        var bom = text.StartsWith("\u00EF\u00BB\u00BF") ? text.Substring(0, 3) : "";
        text = text.Substring(bom.Length);
        var ours = new Regex(@"^[ \t]*" + ModName + @"[ \t]*:[^\r\n]*(\r?\n|\z)", RegexOptions.IgnoreCase | RegexOptions.Multiline);
        bool there = ours.IsMatch(text);
        if (on) text = there ? ours.Replace(ours.Replace(text, "", 100, ours.Match(text).Index + ours.Match(text).Length), ModName + " : 1\r\n", 1) : ModName + " : 1\r\n" + text;
        else if (!there) return;
        else text = ours.Replace(text, "");
        Files.Write(modsTxt, raw.GetBytes(bom + text));
    }

    // ------------------------------------------------------------------ remove
    public static string Remove(string game)
    {
        CheckReady(game);
        if (!CanRemove(game)) return "The cheat menu isn't installed.";
        var mod = At(game, ModPrefix).TrimEnd('\\');
        if (Directory.Exists(mod))
        {
            if ((File.GetAttributes(mod) & FileAttributes.ReparsePoint) != 0) Directory.Delete(mod); // a link: only the link goes, not what it points to
            else Directory.Delete(mod, true);
        }
        if (File.Exists(At(game, ModsTxt))) SetListed(At(game, ModsTxt), false);

        var ours = ReadList(game);
        var loader = At(game, "ue4ss");
        if (ours.Contains(Dll))
        {
            // is there anything in UE4SS that isn't from here?
            var left = Directory.Exists(loader) ? Directory.GetFiles(loader, "*", SearchOption.AllDirectories).Select(f => f.Substring(Bin(game).TrimEnd('\\').Length + 1)).Where(f => !ours.Contains(f) && f != ListFile && !MadeByUe4ss(f)).ToList() : new List<string>();
            bool otherMods = File.Exists(At(game, ModsTxt)) && Regex.IsMatch(File.ReadAllText(At(game, ModsTxt)), @"^\s*[^;\s][^:]*:\s*1", RegexOptions.Multiline);
            if (left.Count > 0 || otherMods) return "Cheat menu removed. UE4SS stays, because there are other mods or files in it.";
            foreach (var f in Directory.Exists(loader) ? Directory.GetFiles(loader, "*", SearchOption.AllDirectories).Where(f => MadeByUe4ss(f.Substring(Bin(game).TrimEnd('\\').Length + 1))) : new string[0]) Files.Delete(f);
        }
        else if (ours.Count == 0) return "Cheat menu removed. UE4SS was there before it, so that stays.";

        bool whole = ours.Contains(Dll);
        if (ours.Contains(Proxy)) Files.Delete(At(game, Proxy)); // first: without it nothing starts any more
        foreach (var f in ours.Where(f => f != Proxy && f != ModsTxt)) Files.Delete(At(game, f));
        if (ours.Contains(ModsTxt) && File.Exists(At(game, ModsTxt)) && File.ReadAllText(At(game, ModsTxt)).Trim().Length == 0) Files.Delete(At(game, ModsTxt));
        Files.Delete(At(game, ListFile)); // last, so Remove can be pressed again if something above was in use
        Prune(loader);
        return whole ? "Everything is removed. Your game is back to normal." : "Cheat menu removed. UE4SS was there before it, so that stays.";
    }

    static bool MadeByUe4ss(string file) { return Regex.IsMatch(file, @"^ue4ss\\(UE4SS\.log|cache\\.*|crash_[^\\]*\.dmp)$", RegexOptions.IgnoreCase); }

    static void Prune(string dir) // empty folders only
    {
        if (!Directory.Exists(dir) || (File.GetAttributes(dir) & FileAttributes.ReparsePoint) != 0) return;
        foreach (var d in Directory.GetDirectories(dir)) Prune(d);
        if (!Directory.EnumerateFileSystemEntries(dir).Any()) Directory.Delete(dir);
    }
}

class Window : Form
{
    static readonly Color Back = Color.FromArgb(18, 18, 18), Field = Color.FromArgb(34, 34, 34), Text1 = Color.FromArgb(235, 235, 235), Text2 = Color.FromArgb(150, 150, 150), Yellow = Color.FromArgb(194, 187, 0);
    readonly TextBox path = new TextBox();
    readonly Label status = new Label();
    readonly Button install, remove, change;
    bool busy;

    public Window(string game)
    {
        Text = "One-armed robber cheat menu";
        Font = new Font("Segoe UI", 10f);
        BackColor = Back; ForeColor = Text1;
        AutoScaleMode = AutoScaleMode.Dpi; AutoScaleDimensions = new SizeF(96f, 96f);
        ClientSize = new Size(520, 246);
        FormBorderStyle = FormBorderStyle.FixedSingle; MaximizeBox = false; StartPosition = FormStartPosition.CenterScreen;

        Controls.Add(new Label { Text = "Game folder", ForeColor = Text2, Location = new Point(22, 22), AutoSize = true });
        path.SetBounds(24, 48, 382, 28); path.BackColor = Field; path.ForeColor = Text1; path.BorderStyle = BorderStyle.FixedSingle; path.ReadOnly = true; path.TabStop = false;
        Controls.Add(path);
        change = Make("Change", 416, 47, 80, 27, false); change.Click += delegate { Browse(); };
        status.SetBounds(22, 90, 476, 80); status.ForeColor = Text1;
        Controls.Add(status);
        install = Make("Install", 24, 180, 230, 42, true); install.Click += delegate { Run(true); };
        remove = Make("Remove", 266, 180, 120, 42, false); remove.Click += delegate { Run(false); };
        AcceptButton = install;
        FormClosing += delegate(object s, FormClosingEventArgs e) { e.Cancel = busy && e.CloseReason == CloseReason.UserClosing; };
        Show(game);
    }

    Button Make(string text, int x, int y, int w, int h, bool main)
    {
        var b = new Button { Text = text, FlatStyle = FlatStyle.Flat, Font = new Font("Segoe UI", main ? 11f : 10f, main ? FontStyle.Bold : FontStyle.Regular) };
        b.SetBounds(x, y, w, h); b.FlatAppearance.BorderSize = 0;
        EventHandler paint = delegate { b.BackColor = main && b.Enabled ? Yellow : Field; b.ForeColor = main ? Color.White : Text1; }; // only yellow when you can press it
        b.EnabledChanged += paint; paint(null, null);
        Controls.Add(b);
        return b;
    }

    void Show(string game)
    {
        path.Text = game ?? "";
        bool ok = Core.IsGame(game);
        change.Enabled = true; install.Enabled = ok; remove.Enabled = ok && Core.CanRemove(game);
        if (!ok)
        {
            status.Text = string.IsNullOrEmpty(game) ? "I couldn't find the game. Click Change and pick the One-armed robber folder." : "That isn't the One-armed robber folder. It should have a folder called OAR in it.";
            return;
        }
        var s = Core.Check(game);
        install.Text = s == Core.State.Older ? "Update" : s == Core.State.Same ? "Install again" : "Install";
        status.Text = s == Core.State.Older ? "You have an older menu. Update keeps your settings."
            : s == Core.State.Same ? "The menu is installed, version " + Core.Installed(game) + "."
            : remove.Enabled ? "Part of the menu is missing. Install puts it back."
            : "Found the game. Most cheats only work when you play alone or host.\n\nThe menu updates itself from GitHub. You can turn that off in its Settings.";
    }

    void Browse()
    {
        using (var d = new FolderBrowserDialog { Description = "Pick the One-armed robber folder (in Steam: right-click the game, Manage, Browse local files)", SelectedPath = path.Text, ShowNewFolderButton = false })
            if (d.ShowDialog(this) == DialogResult.OK) Show(d.SelectedPath);
    }

    void Run(bool installing)
    {
        if (!installing && MessageBox.Show(this, "Remove the cheat menu and its settings?", Text, MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;
        var game = path.Text;
        busy = true; install.Enabled = remove.Enabled = change.Enabled = false; UseWaitCursor = true;
        status.Text = installing ? "Installing, and looking for the newest version..." : "Removing...";
        var w = new BackgroundWorker();
        w.DoWork += delegate(object s, DoWorkEventArgs e) { e.Result = installing ? Core.Install(game) : Core.Remove(game); };
        w.RunWorkerCompleted += delegate(object s, RunWorkerCompletedEventArgs e)
        {
            busy = false; UseWaitCursor = false;
            Show(game);
            status.Text = e.Error == null ? (string)e.Result
                : e.Error is Problem ? e.Error.Message
                : e.Error is UnauthorizedAccessException ? "Windows won't let me write to the game folder. Close this, right-click the setup and choose \"Run as administrator\"."
                : "That didn't work: " + e.Error.Message;
        };
        w.RunWorkerAsync();
    }
}

static class Program
{
    [STAThread]
    static int Main(string[] args)
    {
        Online.Seconds = 20; // someone is waiting
        if (args.Length == 2 && (args[0] == "/install" || args[0] == "/remove"))
        {
            try { Out(args[0] == "/install" ? Core.Install(args[1]) : Core.Remove(args[1])); return 0; }
            catch (Exception e) { Out(e.Message); return 1; }
        }
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        Application.Run(new Window(args.Length == 1 ? args[0] : Core.Find()));
        return 0;
    }

    static void Out(string s) { Console.Out.WriteLine(s); Console.Out.Flush(); }
}
