// Generate both runtime bundles from one UTF-8 shared core.
const fs=require('node:fs'),path=require('node:path');
const root=path.resolve(__dirname,'..');
const read=p=>fs.readFileSync(path.join(root,p),'utf8').replace(/\r\n/g,'\n');
const core=read('core/greek-text.js');
const adapter=read('adapters/windows/greek-text-wsh.inc.js');
const ending="    if(typeof window!=='undefined') window.DwreanGreekText=api;\n}());\n";
if(!core.endsWith(ending))throw Error('Shared core export boundary missing');
const legacy=core.slice(0,-ending.length).replace(
 '/* dwrean Voice Studio — shared Greek text engine. ES5, MIT. */',
 '/* dwrean Voice Studio - Greek text engine v0.2. ES5 for Windows Script Host. */'
)+adapter+"}());\n";
const web="/* Generated from core/greek-text.js; run node scripts/build-web.js. MIT. */\n"+core;
const outputs=[['GreekText.js','\uFEFF'+legacy,'utf16le'],['web/greek-text.js',web,'utf8']];
for(const [rel,content,encoding] of outputs){
 const target=path.join(root,rel);
 if(process.argv.includes('--check')){
   const actual=fs.readFileSync(target,encoding).replace(/\r\n/g,'\n');
   if(actual!==content)throw Error(rel+' is out of sync');
 }else{
   fs.mkdirSync(path.dirname(target),{recursive:true});
   fs.writeFileSync(target,content,encoding);
 }
}
console.log('Windows and browser bundles are synchronized.');
