// Generate a UTF-8 browser build from the existing UTF-16LE Windows engine.
// Keep one source of truth; Windows Script Host I/O stays in GreekText.js.
const fs=require('node:fs');
const path=require('node:path');
const root=path.resolve(__dirname,'..');
const marker="    var fso=new ActiveXObject('Scripting.FileSystemObject'), args=WScript.Arguments;";
const source=fs.readFileSync(path.join(root,'GreekText.js'),'utf16le').replace(/^\uFEFF/,'').replace(/\r\n/g,'\n');
const cut=source.indexOf(marker);
if(cut<0||source.indexOf(marker,cut+1)>=0)throw Error('WSH adapter boundary not found');
const result="/* Generated from GreekText.js; run node scripts/build-web.js. MIT. */\n"+source.slice(0,cut)+"    if(typeof window!=='undefined') window.DwreanGreekText=api;\n}());\n";
const target=path.join(root,'web','greek-text.js');
if(process.argv.includes('--check')){
  if(fs.readFileSync(target,'utf8')!==result)throw Error('Browser build is out of sync');
  console.log('Browser build is synchronized.');
}else{
  fs.mkdirSync(path.dirname(target),{recursive:true});
  fs.writeFileSync(target,result,'utf8');
}
