using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;

// Minimal ID3v2 reader/writer for MP3 files.
// Keeps every frame it does not touch (cover art, DJ software data, BPM, key ...) byte for byte
// and writes the tag back in the same version (2.3 or 2.4). Files without a tag get ID3v2.3.
public class Id3Frame {
    public string Id;
    public byte[] Data;
    public ushort Flags;
}

public class Id3Tag {
    public int Version = 3;           // 3 or 4
    public List<Id3Frame> Frames = new List<Id3Frame>();
    public long AudioStart;           // offset of audio data in the original file
    public bool HadV1;

    static int SyncSafe(byte[] b, int o) { return (b[o] << 21) | (b[o + 1] << 14) | (b[o + 2] << 7) | b[o + 3]; }
    static int BigEndian(byte[] b, int o) { return (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3]; }

    static byte[] RemoveUnsync(byte[] d) {
        var o = new List<byte>(d.Length);
        for (int i = 0; i < d.Length; i++) {
            o.Add(d[i]);
            if (d[i] == 0xFF && i + 1 < d.Length && d[i + 1] == 0x00) i++;
        }
        return o.ToArray();
    }

    static readonly Dictionary<string, string> V22 = new Dictionary<string, string> {
        {"TT2","TIT2"},{"TP1","TPE1"},{"TP2","TPE2"},{"TAL","TALB"},{"TCO","TCON"},{"TRK","TRCK"},
        {"TYE","TYER"},{"TBP","TBPM"},{"TKE","TKEY"},{"COM","COMM"},{"TPA","TPOS"},{"TCM","TCOM"},{"TPB","TPUB"}
    };

    public static Id3Tag Read(string path) {
        var t = new Id3Tag();
        using (var fs = File.OpenRead(path)) {
            var h = new byte[10];
            if (fs.Read(h, 0, 10) == 10 && h[0] == 'I' && h[1] == 'D' && h[2] == '3') {
                int major = h[3];
                int flags = h[5];
                int size = SyncSafe(h, 6);
                var data = new byte[size];
                fs.Read(data, 0, size);
                t.AudioStart = 10 + size + ((flags & 0x10) != 0 ? 10 : 0);
                if (major == 2) {
                    t.Version = 3;
                    if ((flags & 0x80) != 0) data = RemoveUnsync(data);
                    int p = 0;
                    while (p + 6 <= data.Length && data[p] != 0) {
                        string id = Encoding.ASCII.GetString(data, p, 3);
                        int fsz = (data[p + 3] << 16) | (data[p + 4] << 8) | data[p + 5];
                        p += 6;
                        if (fsz <= 0 || p + fsz > data.Length) break;
                        var fd = new byte[fsz];
                        Array.Copy(data, p, fd, 0, fsz);
                        p += fsz;
                        if (id == "PIC" && fd.Length > 5) {
                            // enc, 3-char format, type, description... -> APIC
                            string fmt = Encoding.ASCII.GetString(fd, 1, 3).ToUpperInvariant();
                            string mime = fmt == "PNG" ? "image/png" : "image/jpeg";
                            var nd = new List<byte> { fd[0] };
                            nd.AddRange(Encoding.ASCII.GetBytes(mime)); nd.Add(0);
                            nd.AddRange(fd.Skip(4));
                            t.Frames.Add(new Id3Frame { Id = "APIC", Data = nd.ToArray() });
                        } else if (V22.ContainsKey(id)) {
                            t.Frames.Add(new Id3Frame { Id = V22[id], Data = fd });
                        }
                    }
                } else if (major == 3 || major == 4) {
                    t.Version = major;
                    if (major == 3 && (flags & 0x80) != 0) data = RemoveUnsync(data);
                    int p = 0;
                    if ((flags & 0x40) != 0) { // extended header
                        int ext = major == 4 ? SyncSafe(data, 0) : BigEndian(data, 0) + 4;
                        p = ext;
                    }
                    while (p + 10 <= data.Length && data[p] != 0) {
                        string id = Encoding.ASCII.GetString(data, p, 4);
                        int fsz = major == 4 ? SyncSafe(data, p + 4) : BigEndian(data, p + 4);
                        ushort ff = (ushort)((data[p + 8] << 8) | data[p + 9]);
                        p += 10;
                        if (fsz < 0 || p + fsz > data.Length) break;
                        var fd = new byte[fsz];
                        Array.Copy(data, p, fd, 0, fsz);
                        p += fsz;
                        if (major == 4 && (ff & 0x0002) != 0) { fd = RemoveUnsync(fd); ff = (ushort)(ff & ~0x0002); }
                        t.Frames.Add(new Id3Frame { Id = id, Data = fd, Flags = ff });
                    }
                }
            }
            if (fs.Length >= 128) {
                fs.Seek(-128, SeekOrigin.End);
                var v1 = new byte[3];
                fs.Read(v1, 0, 3);
                t.HadV1 = v1[0] == 'T' && v1[1] == 'A' && v1[2] == 'G';
            }
        }
        return t;
    }

    public static string DecodeText(byte[] d, int start, out int end) {
        end = d.Length;
        if (start >= d.Length) return "";
        int enc = d[start];
        int s = start + 1;
        if (enc == 1 || enc == 2) {
            int e = s;
            while (e + 1 < d.Length && !(d[e] == 0 && d[e + 1] == 0)) e += 2;
            end = Math.Min(e + 2, d.Length);
            if (enc == 1 && e - s >= 2) {
                if (d[s] == 0xFF && d[s + 1] == 0xFE) return Encoding.Unicode.GetString(d, s + 2, e - s - 2);
                if (d[s] == 0xFE && d[s + 1] == 0xFF) return Encoding.BigEndianUnicode.GetString(d, s + 2, e - s - 2);
            }
            return Encoding.BigEndianUnicode.GetString(d, s, Math.Max(e - s, 0));
        } else {
            int e = s;
            while (e < d.Length && d[e] != 0) e++;
            end = Math.Min(e + 1, d.Length);
            return (enc == 3 ? Encoding.UTF8 : Encoding.GetEncoding(28591)).GetString(d, s, e - s);
        }
    }

    public string Text(string id) {
        var f = Frames.FirstOrDefault(x => x.Id == id);
        if (f == null || f.Data.Length < 1) return "";
        int end;
        return DecodeText(f.Data, 0, out end).Replace("\0", " / ").Trim();
    }

    public string Comments() {
        var parts = new List<string>();
        foreach (var f in Frames.Where(x => x.Id == "COMM" && x.Data.Length > 4)) {
            int end;
            var d = f.Data;
            var tmp = new byte[d.Length - 3];
            tmp[0] = d[0];
            Array.Copy(d, 4, tmp, 1, d.Length - 4);
            DecodeText(tmp, 0, out end);               // description
            var rest = new byte[tmp.Length - end + 1];
            rest[0] = d[0];
            Array.Copy(tmp, end, rest, 1, tmp.Length - end);
            parts.Add(DecodeText(rest, 0, out end));
        }
        return string.Join(" | ", parts);
    }

    public bool HasPicture { get { return Frames.Any(x => x.Id == "APIC"); } }

    public void SetText(string id, string value) {
        Frames.RemoveAll(x => x.Id == id);
        if (string.IsNullOrEmpty(value)) return;
        byte[] body;
        if (Version == 4) {
            body = new byte[] { 3 }.Concat(Encoding.UTF8.GetBytes(value)).ToArray();
        } else {
            body = new byte[] { 1, 0xFF, 0xFE }.Concat(Encoding.Unicode.GetBytes(value)).ToArray();
        }
        Frames.Add(new Id3Frame { Id = id, Data = body });
    }

    static byte[] SyncSafeBytes(int v) { return new byte[] { (byte)((v >> 21) & 0x7F), (byte)((v >> 14) & 0x7F), (byte)((v >> 7) & 0x7F), (byte)(v & 0x7F) }; }
    static byte[] BigEndianBytes(int v) { return new byte[] { (byte)(v >> 24), (byte)(v >> 16), (byte)(v >> 8), (byte)v }; }

    /// Writes the tag plus the audio of `source` to `target` (target may equal source).
    public void Write(string source, string target) {
        byte[] audio;
        using (var fs = File.OpenRead(source)) {
            long len = fs.Length - AudioStart - (HadV1 ? 128 : 0);
            audio = new byte[Math.Max(len, 0)];
            fs.Seek(AudioStart, SeekOrigin.Begin);
            int read = 0;
            while (read < audio.Length) { int n = fs.Read(audio, read, audio.Length - read); if (n <= 0) break; read += n; }
        }
        var body = new MemoryStream();
        foreach (var f in Frames) {
            body.Write(Encoding.ASCII.GetBytes(f.Id), 0, 4);
            var sz = Version == 4 ? SyncSafeBytes(f.Data.Length) : BigEndianBytes(f.Data.Length);
            body.Write(sz, 0, 4);
            body.WriteByte((byte)(f.Flags >> 8)); body.WriteByte((byte)f.Flags);
            body.Write(f.Data, 0, f.Data.Length);
        }
        var padding = new byte[1024];
        body.Write(padding, 0, padding.Length);
        var tagBody = body.ToArray();
        var tmp = target + ".tmp";
        using (var o = File.Create(tmp)) {
            o.Write(new byte[] { (byte)'I', (byte)'D', (byte)'3', (byte)Version, 0, 0 }, 0, 6);
            o.Write(SyncSafeBytes(tagBody.Length), 0, 4);
            o.Write(tagBody, 0, tagBody.Length);
            o.Write(audio, 0, audio.Length);
        }
        if (File.Exists(target)) File.Delete(target);
        File.Move(tmp, target);
    }
}
