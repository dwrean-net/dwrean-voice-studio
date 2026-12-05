/* Native x64 Windows GUI launcher. No external runtime or administrator rights. */
typedef unsigned long DWORD;
typedef int BOOL;
typedef unsigned short WORD;
typedef __WCHAR_TYPE__ WCHAR;
typedef void *HANDLE;
typedef struct { DWORD cb; WCHAR *lpReserved,*lpDesktop,*lpTitle; DWORD dwX,dwY,dwXSize,dwYSize,dwXCountChars,dwYCountChars,dwFillAttribute,dwFlags; WORD wShowWindow,cbReserved2; unsigned char *lpReserved2; HANDLE hStdInput,hStdOutput,hStdError; } STARTUPINFO;
typedef struct { HANDLE hProcess,hThread; DWORD dwProcessId,dwThreadId; } PROCESSINFO;
__declspec(dllimport) DWORD __stdcall GetModuleFileNameW(HANDLE,WCHAR*,DWORD);
__declspec(dllimport) unsigned int __stdcall GetSystemDirectoryW(WCHAR*,unsigned int);
__declspec(dllimport) BOOL __stdcall CreateProcessW(const WCHAR*,WCHAR*,void*,void*,BOOL,DWORD,void*,const WCHAR*,STARTUPINFO*,PROCESSINFO*);
__declspec(dllimport) BOOL __stdcall CloseHandle(HANDLE);
__declspec(dllimport) void __stdcall ExitProcess(unsigned int);
__declspec(dllimport) int __stdcall MessageBoxW(HANDLE,const WCHAR*,const WCHAR*,unsigned int);
__declspec(dllimport) DWORD __stdcall GetFileAttributesW(const WCHAR*);
static WCHAR root[32768], powershell[32768], script[32768], cmd[32768];
static STARTUPINFO si; static PROCESSINFO pi;
static unsigned int len(const WCHAR *s){unsigned int n=0;while(s[n])n++;return n;}
static int append(WCHAR *d,const WCHAR*s){unsigned int n=len(d),m=len(s);if(n+m>=32767)return 0;for(unsigned int i=0;i<=m;i++)d[n+i]=s[i];return 1;}
static void fail(const WCHAR *s){MessageBoxW(0,s,L"dwrean Voice Studio",0x10);ExitProcess(1);}
void entry(void){
    DWORD n=GetModuleFileNameW(0,root,32768);if(!n||n>=32768)fail(L"Unable to locate the application folder.");
    while(n && root[n-1]!=L'\\')n--;if(!n)fail(L"Unable to locate the application folder.");root[n]=0;
    if(!append(script,root)||!append(script,L"VoiceStudio.ps1"))fail(L"Application path is too long.");
    if(GetFileAttributesW(script)==0xffffffffUL)fail(L"Δεν βρέθηκε το VoiceStudio.ps1. Αποσυμπίεσε ολόκληρο το ZIP στον ίδιο φάκελο.");
    n=GetSystemDirectoryW(powershell,32768);if(!n||n>=32768||!append(powershell,L"\\WindowsPowerShell\\v1.0\\powershell.exe"))fail(L"Windows PowerShell was not found.");
    if(!append(cmd,L"\"")||!append(cmd,powershell)||!append(cmd,L"\" -NoLogo -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File \"")||!append(cmd,script)||!append(cmd,L"\""))fail(L"Application path is too long.");
    si.cb=sizeof(si);si.dwFlags=1;si.wShowWindow=0;
    if(!CreateProcessW(powershell,cmd,0,0,0,0x08000000,0,root,&si,&pi))fail(L"Αδυναμία εκκίνησης του dwrean Voice Studio. Δοκίμασε το 04-VoiceStudio.cmd για έλεγχο.");
    CloseHandle(pi.hThread);CloseHandle(pi.hProcess);ExitProcess(0);
}
