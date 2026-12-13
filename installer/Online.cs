// Looks for a newer menu on GitHub. Used by both the setup and the updater.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Net;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;

// Replacing files so that there's always a whole one in place, the old or the new.
static class Files
{
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    static extern bool MoveFileEx(string from, string to, int flags);

    // a virus scanner often holds a fresh file for a moment, so try for a few seconds
    static void Patiently(Action a)
    {
        for (int i = 0; ; i++)
        {
            try { a(); return; }
            catch (Exception e)
            {
                if (i >= 20 || !(e is IOException || e is UnauthorizedAccessException)) throw;
                Thread.Sleep(150);
            }
        }
    }

    public static void Move(string from, string to)
    {
        Patiently(() =>
        {
            if (File.Exists(to)) File.SetAttributes(to, FileAttributes.Normal);
            if (MoveFileEx(from, to, 1 | 8)) return; // replace, and wait until it's on the disk
            int error = Marshal.GetLastWin32Error();
            if (error == 5) throw new UnauthorizedAccessException("Windows won't let me write " + Path.GetFileName(to));
            throw new IOException("Windows couldn't write " + Path.GetFileName(to) + " (" + error + ")");
        });
    }

    public static string Stage(string path, byte[] data)
    {
        var tmp = path + ".new";
        Directory.CreateDirectory(Path.GetDirectoryName(path));
        Patiently(() => File.WriteAllBytes(tmp, data));
        return tmp;
    }

    public static void Delete(string path) { Patiently(() => { if (File.Exists(path)) { File.SetAttributes(path, FileAttributes.Normal); File.Delete(path); } }); }

    public static bool Same(string path, byte[] data) { return File.Exists(path) && File.ReadAllBytes(path).SequenceEqual(data); }

    public static void Write(string path, byte[] data)
    {
        if (Same(path, data)) return;
        var tmp = Stage(path, data);
        try { Move(tmp, path); }
        catch { try { File.Delete(tmp); } catch { } throw; }
    }
}

static class Online
{
    // a test can point this somewhere else; everyone else gets GitHub
    static readonly string Releases = Environment.GetEnvironmentVariable("OAR_MENU_TEST_RELEASES") ?? "https://github.com/lagonman9-crypto/oar-cheat-menu/releases";
    public static int Seconds = 60; // for one download, from start to finish

    static byte[] Get(string url, int limit)
    {
        ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072; // TLS 1.2
        var clock = Stopwatch.StartNew();
        var r = WebRequest.Create(url);
        r.Timeout = Math.Min(Seconds, 15) * 1000;
        var http = r as HttpWebRequest;
        if (http != null) { http.UserAgent = "oar-cheat-menu"; http.ReadWriteTimeout = r.Timeout; }
        using (var a = r.GetResponse())
        using (var s = a.GetResponseStream())
        using (var m = new MemoryStream())
        {
            var b = new byte[65536]; int n;
            while ((n = s.Read(b, 0, b.Length)) > 0)
            {
                m.Write(b, 0, n);
                if (m.Length > limit) throw new InvalidDataException("that file is too big");
                if (clock.Elapsed.TotalSeconds > Seconds) throw new TimeoutException("the download took too long");
            }
            return m.ToArray();
        }
    }

    static string Hash(byte[] data) { using (var h = SHA256.Create()) return string.Concat(h.ComputeHash(data).Select(x => x.ToString("x2"))); }

    public static Version MenuVersion(byte[] lua)
    {
        var m = Regex.Match(Encoding.UTF8.GetString(lua), "^local VERSION = \"(\\d+\\.\\d+\\.\\d+)\"", RegexOptions.Multiline);
        return m.Success ? new Version(m.Groups[1].Value) : new Version(0, 0, 0);
    }

    // mod = the OARCheatMenu folder. Returns the version that's in place now.
    public static Version Update(string mod)
    {
        string scripts = Path.Combine(mod, "Scripts"), menu = Path.Combine(scripts, "menu.lua"), loader = Path.Combine(scripts, "main.lua"), updater = Path.Combine(mod, "Updater.exe");
        var have = File.Exists(menu) ? MenuVersion(File.ReadAllBytes(menu)) : new Version(0, 0, 0);

        // version.txt:   version = 1.2.3   then   file name = sha256
        var info = new Dictionary<string, string>();
        foreach (Match m in Regex.Matches(Encoding.UTF8.GetString(Get(Releases + "/latest/download/version.txt", 10000)), @"^([\w.]+) = ([\w.]+)\s*$", RegexOptions.Multiline))
            info[m.Groups[1].Value] = m.Groups[2].Value;
        if (!info.ContainsKey("version") || !Regex.IsMatch(info["version"], @"^\d{1,5}\.\d{1,5}\.\d{1,5}$")) throw new InvalidDataException("version.txt makes no sense");
        var latest = new Version(info["version"]);
        if (latest < have) return have; // never go back to an older one

        // download and check everything before touching anything
        var changes = new List<KeyValuePair<string, byte[]>>();
        foreach (var path in new[] { loader, updater, menu }) // the menu last: its version number says the update is complete
        {
            var name = Path.GetFileName(path);
            if (!info.ContainsKey(name)) { if (path == menu) throw new InvalidDataException("version.txt doesn't list the menu"); continue; }
            if (path == menu ? latest == have : File.Exists(path) && Hash(File.ReadAllBytes(path)) == info[name]) continue;
            var data = Get(Releases + "/download/v" + latest + "/" + name, 20000000);
            if (Hash(data) != info[name]) throw new InvalidDataException(name + " arrived damaged");
            if (path == menu && MenuVersion(data) != latest) throw new InvalidDataException("menu.lua isn't the version it should be");
            changes.Add(new KeyValuePair<string, byte[]>(path, data));
        }
        if (changes.Count > 0) Apply(changes, menu, updater, have);
        return changes.Any(c => c.Key == menu) ? latest : have;
    }

    static void Apply(List<KeyValuePair<string, byte[]>> changes, string menu, string updater, Version have)
    {
        var undo = new Stack<Action>();
        try
        {
            foreach (var c in changes) Files.Stage(c.Key, c.Value);
            foreach (var c in changes)
            {
                var path = c.Key;
                if (path == menu) KeepPrevious(menu, have);
                if (path == updater && File.Exists(path)) // a running exe can be renamed, not replaced
                {
                    Files.Move(path, path + ".old");
                    undo.Push(() => Files.Move(path + ".old", path));
                    Files.Move(path + ".new", path);
                    continue;
                }
                var before = File.Exists(path) ? File.ReadAllBytes(path) : null;
                Files.Move(path + ".new", path);
                undo.Push(() => { if (before == null) Files.Delete(path); else Files.Write(path, before); });
            }
        }
        catch
        {
            while (undo.Count > 0) try { undo.Pop()(); } catch { }
            foreach (var c in changes) try { File.Delete(c.Key + ".new"); } catch { }
            throw;
        }
    }

    // The loader falls back to menu.previous.lua if a new menu won't start, so only keep one that did:
    // the menu writes its version to works.txt once it's running.
    static void KeepPrevious(string menu, Version have)
    {
        if (!File.Exists(menu)) return;
        string scripts = Path.GetDirectoryName(menu), works = Path.Combine(scripts, "works.txt"), previous = Path.Combine(scripts, "menu.previous.lua");
        bool proven = File.Exists(works) && File.ReadAllText(works).Trim() == have.ToString();
        if (proven || !File.Exists(previous)) Files.Write(previous, File.ReadAllBytes(menu));
    }
}
