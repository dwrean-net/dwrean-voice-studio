using System;
using System.Runtime.InteropServices;

// The WPF window runs in powershell.exe. Identify it separately to Explorer.
public static class DvsTaskbarIdentity
{
    private const string AppId = "dwrean.VoiceStudio";
    private static readonly Guid AppModel = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3");
    [DllImport("shell32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    private static extern int SetCurrentProcessExplicitAppUserModelID([MarshalAs(UnmanagedType.LPWStr)] string appId);
    [DllImport("shell32.dll", ExactSpelling = true)]
    private static extern int SHGetPropertyStoreForWindow(IntPtr hwnd, ref Guid iid, [MarshalAs(UnmanagedType.Interface)] out IPropertyStore store);
    [StructLayout(LayoutKind.Sequential, Pack = 4)]
    private struct PropertyKey { public Guid fmtid; public uint pid; }
    [StructLayout(LayoutKind.Sequential)]
    private struct PropVariant {
        public ushort vt, reserved1, reserved2, reserved3;
        public IntPtr pointer, unionPadding;
    }
    [ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IPropertyStore {
        [PreserveSig] int GetCount(out uint count);
        [PreserveSig] int GetAt(uint index, out PropertyKey key);
        [PreserveSig] int GetValue(ref PropertyKey key, out PropVariant value);
        [PreserveSig] int SetValue(ref PropertyKey key, ref PropVariant value);
        [PreserveSig] int Commit();
    }
    public static void SetProcessIdentity() {
        Marshal.ThrowExceptionForHR(SetCurrentProcessExplicitAppUserModelID(AppId));
    }
    private static void Put(IPropertyStore store, uint id, string text) {
        PropertyKey key = new PropertyKey { fmtid = AppModel, pid = id };
        PropVariant value = new PropVariant { vt = 31, pointer = Marshal.StringToCoTaskMemUni(text) };
        try { Marshal.ThrowExceptionForHR(store.SetValue(ref key, ref value)); }
        finally { Marshal.FreeCoTaskMem(value.pointer); }
    }
    public static void SetWindowIdentity(IntPtr hwnd, string exe) {
        Guid iid = typeof(IPropertyStore).GUID;
        IPropertyStore store;
        Marshal.ThrowExceptionForHR(SHGetPropertyStoreForWindow(hwnd, ref iid, out store));
        try {
            // Configure pin/relaunch information before setting the window AppUserModelID.
            Put(store, 2, "\"" + exe + "\"");
            Put(store, 3, exe + ",0");
            Put(store, 4, "@" + exe + ",-1");
            Put(store, 5, AppId);
        } finally { Marshal.ReleaseComObject(store); }
    }
}
