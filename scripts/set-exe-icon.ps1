param(
    [Parameter(Mandatory=$true)][string]$ExePath,
    [Parameter(Mandatory=$true)][string]$IcoPath
)

$ErrorActionPreference = "Stop"
$exeFull = (Resolve-Path $ExePath).Path
$icoFull = (Resolve-Path $IcoPath).Path

Add-Type -TypeDefinition @"
using System;
using System.IO;
using System.Runtime.InteropServices;

public static class Win32IconEmbedder {
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern IntPtr BeginUpdateResource(string pFileName, bool bDeleteExistingResources);

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool UpdateResource(IntPtr hUpdate, IntPtr lpType, IntPtr lpName, ushort wLanguage, byte[] lpData, uint cbData);

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool EndUpdateResource(IntPtr hUpdate, bool fDiscard);

    public static void Embed(string exePath, string icoPath) {
        byte[] ico = File.ReadAllBytes(icoPath);
        if (ico.Length < 6) throw new Exception("Invalid ICO file");
        ushort count = BitConverter.ToUInt16(ico, 4);

        IntPtr hUpdate = BeginUpdateResource(exePath, false);
        if (hUpdate == IntPtr.Zero) throw new Exception("BeginUpdateResource failed: " + Marshal.GetLastWin32Error());

        bool ok = false;
        try {
            // Build GRPICONDIR (6 bytes header + 14 bytes per entry)
            byte[] grp = new byte[6 + 14 * count];
            Buffer.BlockCopy(ico, 0, grp, 0, 6);

            for (ushort i = 0; i < count; i++) {
                int srcOff = 6 + 16 * i;
                int dstOff = 6 + 14 * i;
                uint imgBytes = BitConverter.ToUInt32(ico, srcOff + 8);
                uint imgOffset = BitConverter.ToUInt32(ico, srcOff + 12);

                byte[] imgData = new byte[imgBytes];
                Buffer.BlockCopy(ico, (int)imgOffset, imgData, 0, (int)imgBytes);

                ushort iconId = (ushort)(i + 1);
                if (!UpdateResource(hUpdate, (IntPtr)3, (IntPtr)iconId, 0, imgData, imgBytes))
                    throw new Exception("UpdateResource RT_ICON failed: " + Marshal.GetLastWin32Error());

                // Copy first 12 bytes of ICONDIRENTRY into GRPICONDIRENTRY + 2-byte nID
                Buffer.BlockCopy(ico, srcOff, grp, dstOff, 12);
                grp[dstOff + 12] = (byte)(iconId & 0xFF);
                grp[dstOff + 13] = (byte)((iconId >> 8) & 0xFF);
            }

            if (!UpdateResource(hUpdate, (IntPtr)14, (IntPtr)1, 0, grp, (uint)grp.Length))
                throw new Exception("UpdateResource RT_GROUP_ICON failed: " + Marshal.GetLastWin32Error());

            ok = true;
        } finally {
            if (!EndUpdateResource(hUpdate, !ok))
                throw new Exception("EndUpdateResource failed: " + Marshal.GetLastWin32Error());
        }
    }

    public static void SetGuiSubsystem(string exePath) {
        using (var fs = new FileStream(exePath, FileMode.Open, FileAccess.ReadWrite, FileShare.None))
        using (var br = new BinaryReader(fs))
        using (var bw = new BinaryWriter(fs)) {
            fs.Seek(0x3C, SeekOrigin.Begin);
            int peOffset = br.ReadInt32();
            fs.Seek(peOffset, SeekOrigin.Begin);
            uint peSig = br.ReadUInt32();
            if (peSig != 0x00004550) throw new Exception("Invalid PE signature");
            // OptionalHeader starts at peOffset + 24; Subsystem (u16) is at OptionalHeader + 68
            fs.Seek(peOffset + 24 + 68, SeekOrigin.Begin);
            bw.Write((ushort)2); // IMAGE_SUBSYSTEM_WINDOWS_GUI (no console window)
        }
    }
}
"@

[Win32IconEmbedder]::Embed($exeFull, $icoFull)
[Win32IconEmbedder]::SetGuiSubsystem($exeFull)
Write-Host "Embedded $icoFull + set GUI subsystem -> $exeFull"
