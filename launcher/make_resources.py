# Generate Win32 .res from multi-size ICO (RT_ICON + RT_GROUP_ICON).
import struct,sys
from pathlib import Path
ico=Path(sys.argv[1]).read_bytes(); count=struct.unpack_from('<H',ico,4)[0]
assert ico[:4]==b'\0\0\1\0' and count
pad=lambda b:b+b'\0'*(-len(b)%4)
def res(typ,name,data):
    h=struct.pack('<HHHHIHHII',0xffff,typ,0xffff,name,0,0x1030,0,0,0)
    return struct.pack('<II',len(data),8+len(h))+h+pad(data)
# Standard null resource header.
out=struct.pack('<IIHHHHIHHII',0,32,0xffff,0,0xffff,0,0,0,0,0,0)
group=ico[:6]
for i in range(count):
    e=ico[6+i*16:22+i*16]; size,off=struct.unpack_from('<II',e,8)
    out+=res(3,i+1,ico[off:off+size]); group+=e[:12]+struct.pack('<H',i+1)
out+=res(14,101,group)
manifest=b'''<?xml version="1.0" encoding="UTF-8" standalone="yes"?><assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0"><assemblyIdentity version="1.0.0.0" processorArchitecture="amd64" name="dwrean.VoiceStudio" type="win32"/><description>dwrean Voice Studio</description><trustInfo xmlns="urn:schemas-microsoft-com:asm.v3"><security><requestedPrivileges><requestedExecutionLevel level="asInvoker" uiAccess="false"/></requestedPrivileges></security></trustInfo></assembly>'''
out+=res(24,1,manifest)
# RT_STRING block 1; entry 1 is the shell relaunch display name.
name='dwrean Voice Studio'.encode('utf-16le')
strings=struct.pack('<H',0)+struct.pack('<H',len(name)//2)+name+struct.pack('<H',0)*14
out+=res(6,1,strings)
Path(sys.argv[2]).write_bytes(out)
