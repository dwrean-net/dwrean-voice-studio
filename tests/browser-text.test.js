const assert=require('node:assert/strict');
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path');
const root=path.resolve(__dirname,'..');
const win={module:{exports:{}}},browser={window:{}};
vm.runInNewContext(fs.readFileSync(path.join(root,'GreekText.js'),'utf16le').replace(/^\uFEFF/,''),win);
vm.runInNewContext(fs.readFileSync(path.join(root,'web','greek-text.js'),'utf8'),browser);
const a=win.module.exports,b=browser.window.DwreanGreekText;
const core=require('../core/greek-text.js');
assert.ok(b);
const texts=['25€ και 15%','05/12/2026, 10:30','Windows 11 και USB','https://example.com/123','Blogger και USB','0012','Πώς είσαι?','α'.repeat(1000),'Αυτό είναι ένα άρθρο.\n\nΤέλος.','', '😀'.repeat(200),Array(2000).fill('Αυτό είναι ένα μεγάλο άρθρο.').join(' ')];
for(const input of texts){
  const lex=[['USB','δοκιμή'],['Blogger','μπλόγκερ']];
  assert.equal(b.normalize(input,lex),a.normalize(input,lex));
  assert.equal(core.normalize(input,lex),a.normalize(input,lex));
  assert.equal(JSON.stringify(core.split(core.normalize(input,lex),300)),JSON.stringify(a.split(a.normalize(input,lex),300)));
  assert.equal(JSON.stringify(b.split(b.normalize(input,lex),300)),JSON.stringify(a.split(a.normalize(input,lex),300)));
}
for(const n of ['0','123','0012','1.234,56','-5'])assert.equal(b.number(n),a.number(n));
assert.equal(b.normalize('25€'),'είκοσι πέντε ευρώ');
assert.equal(b.normalize('Windows 11'),'γουίντοους έντεκα');
console.log('Browser API and Windows engine match across '+texts.length+' text cases and 5 numeric cases.');
