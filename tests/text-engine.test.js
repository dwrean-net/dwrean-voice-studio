const assert=require('assert');
const fs=require('fs'), vm=require('vm'), path=require('path');
const sandbox={module:{exports:{}}};
vm.runInNewContext(fs.readFileSync(path.join(__dirname,'../GreekText.js'),'utf16le').replace(/^\uFEFF/,''),sandbox);
const g=sandbox.module.exports;
const cases=[
['25€','είκοσι πέντε ευρώ'],['€ 25','είκοσι πέντε ευρώ'],['15%','δεκαπέντε τοις εκατό'],['05/12/2026','πέντε Δεκεμβρίου του δύο χιλιάδες είκοσι έξι'],['01/01/2026','πρώτη Ιανουαρίου του δύο χιλιάδες είκοσι έξι'],['29/02/2024','είκοσι εννέα Φεβρουαρίου του δύο χιλιάδες είκοσι τέσσερα'],['29/02/2025','29/02/2025'],['10:30','δέκα και μισή'],['23:30','είκοσι τρεις και τριάντα'],['01:00','μία ακριβώς'],['3,5 GB','τρία κόμμα πέντε γιγαμπάιτ'],['1.234,56 €','χίλια διακόσια τριάντα τέσσερα κόμμα πέντε έξι ευρώ'],['Windows 11','γουίντοους έντεκα'],['π.χ. USB, PDF και dwrean.net','για παράδειγμα γιου ες μπι, πι ντι εφ και δωρεάν τελεία νετ'],['-5','μείον πέντε'],['0012','μηδέν μηδέν ένα δύο'],['1.000.000','ένα εκατομμύριο'],['https://example.com/123','https://example.com/123'],['a123@example.com','a123@example.com'],['MP3 και WAV','εμ πι τρία και γουέιβ'],['PDF PDF','πι ντι εφ πι ντι εφ'],['0,05','μηδέν κόμμα μηδέν πέντε'],['3.5','τρία κόμμα πέντε'],['Πώς είσαι?','Πώς είσαι;']];
for(const [a,b] of cases)assert.strictEqual(g.normalize(a),b,a);
assert.strictEqual(g.normalize('USB και Blogger',[['USB','δοκιμή'],['Blogger','μπλόγκερ']]),'δοκιμή και μπλόγκερ');
assert.strictEqual(g.normalize('USBX'),'USBX');
const many=Array(100).fill('USB').join(' ');assert.strictEqual(g.normalize(many),Array(100).fill('γιου ες μπι').join(' '));
let long=Array(2000).fill('Αυτό είναι ένα μεγάλο άρθρο.').join(' ')+'\n\nΤέλος.';
let chunks=g.split(long,300);assert(chunks.length>100);assert(chunks.every(x=>x.text.length<=301));assert.strictEqual(chunks.map(x=>x.raw).join(' '),long.replace(/\s+/g,' '));assert.strictEqual(chunks.at(-1).pause,350);
let word='α'.repeat(1000);assert.strictEqual(g.split(word).map(x=>x.raw).join(''),word);
assert.strictEqual(g.split('  ').length,0);
console.log(`${cases.length+7} groups passed; long text: ${long.length} chars, ${chunks.length} chunks.`);
