/* Generated from GreekText.js; run node scripts/build-web.js. MIT. */
/* dwrean Voice Studio - Greek text engine v0.2. ES5 for Windows Script Host. */
(function () {
    var units=['μηδέν','ένα','δύο','τρία','τέσσερα','πέντε','έξι','επτά','οκτώ','εννέα','δέκα','έντεκα','δώδεκα','δεκατρία','δεκατέσσερα','δεκαπέντε','δεκαέξι','δεκαεπτά','δεκαοκτώ','δεκαεννέα'];
    var tens=['','','είκοσι','τριάντα','σαράντα','πενήντα','εξήντα','εβδομήντα','ογδόντα','ενενήντα'];
    var hundreds=['','εκατό','διακόσια','τριακόσια','τετρακόσια','πεντακόσια','εξακόσια','επτακόσια','οκτακόσια','εννιακόσια'];
    var fem=['μηδέν','μία','δύο','τρεις','τέσσερις'], masc=['μηδέν','ένας','δύο','τρεις','τέσσερις'];
    var months=['','Ιανουαρίου','Φεβρουαρίου','Μαρτίου','Απριλίου','Μαΐου','Ιουνίου','Ιουλίου','Αυγούστου','Σεπτεμβρίου','Οκτωβρίου','Νοεμβρίου','Δεκεμβρίου'];
    function small(n,g) {
        var a=[], h=Math.floor(n/100), r=n%100;
        if(h) { if(h===1) a.push(r?'εκατόν':'εκατό'); else if(g==='f') a.push(['','','διακόσιες','τριακόσιες','τετρακόσιες','πεντακόσιες','εξακόσιες','επτακόσιες','οκτακόσιες','εννιακόσιες'][h]); else if(g==='m') a.push(['','','διακόσιοι','τριακόσιοι','τετρακόσιοι','πεντακόσιοι','εξακόσιοι','επτακόσιοι','οκτακόσιοι','εννιακόσιοι'][h]); else a.push(hundreds[h]); }
        if(r>=20){a.push(tens[Math.floor(r/10)]);r%=10;}
        if(r) { if(r===13&&g!=='n')a.push('δεκατρείς');else if(r===14&&g!=='n')a.push('δεκατέσσερις');else a.push(r<5&&g==='f'?fem[r]:r<5&&g==='m'?masc[r]:units[r]); }
        return a.join(' ');
    }
    function integer(n,g){
        g=g||'n'; if(n===0)return units[0]; var a=[], q;
        if(n>=1000000000){q=Math.floor(n/1000000000);a.push(q===1?'ένα δισεκατομμύριο':integer(q)+' δισεκατομμύρια');n%=1000000000;}
        if(n>=1000000){q=Math.floor(n/1000000);a.push(q===1?'ένα εκατομμύριο':integer(q)+' εκατομμύρια');n%=1000000;}
        if(n>=1000){q=Math.floor(n/1000);a.push(q===1?'χίλια':small(q,'f')+' χιλιάδες');n%=1000;}
        if(n)a.push(small(n,g));return a.join(' ');
    }
    function digits(s){return s.replace(/\d/g,function(d){return units[+d]+' ';}).replace(/\s+$/,'');}
    function number(s,g){
        var sign=''; if(s.charAt(0)==='-'||s.charAt(0)==='−'){sign='μείον ';s=s.slice(1);}else if(s.charAt(0)==='+'){sign='συν ';s=s.slice(1);}
        if(s.indexOf(',')>=0){var p=s.split(',');return sign+number(p[0],g)+' κόμμα '+digits(p[1]);}
        if(/^\d{1,3}(\.\d{3})+$/.test(s))s=s.replace(/\./g,'');
        else if(s.indexOf('.')>=0){var p2=s.split('.');return sign+number(p2[0],g)+' κόμμα '+digits(p2[1]);}
        if(s.length>12||(/^0\d/.test(s)))return sign+digits(s);
        return sign+integer(+s,g);
    }
    var defaults=[['dwrean.net','δωρεάν τελεία νετ'],['π.χ.','για παράδειγμα'],['κ.λπ.','και λοιπά'],['κ.ά.','και άλλα'],['δηλ.','δηλαδή'],['κ.ο.κ.','και ούτω καθεξής'],['Η/Υ','ηλεκτρονικός υπολογιστής'],['Windows','γουίντοους'],['Android','άντροϊντ'],['Microsoft','μάικροσοφτ'],['Google','γκουγκλ'],['Wi-Fi','γουάι φάι'],['Bluetooth','μπλούτουθ'],['USB','γιου ες μπι'],['PDF','πι ντι εφ'],['SSD','ες ες ντι'],['HDD','έιτς ντι ντι'],['CPU','σι πι γιου'],['GPU','τζι πι γιου'],['RAM','ραμ'],['AI','έι άι'],['MP3','εμ πι τρία'],['WAV','γουέιβ'],['TXT','τι εξ τι'],['GitHub','γκίτχαμπ'],['Pocket TTS','πόκετ τι τι ες'],['GB','γιγαμπάιτ'],['MB','μεγαμπάιτ'],['KB','κιλομπάιτ'],['TB','τεραμπάιτ']];
    function esc(s){return s.replace(/[.*+?^${}()|[\]\\]/g,'\\$&');}
    var word='\uE000\uE001A-Za-z0-9_Α-Ωα-ωΆΈΉΊΌΎΏάέήίόύώϊϋΐΰ';
    function normalize(text,custom){
        var saved=[];
        // Use alphabetic placeholders of arbitrary length, so number replacement cannot alter them.
        function protect(s){var k=saved.length, code='';saved.push(s);do{code=String.fromCharCode(65+k%26)+code;k=Math.floor(k/26)-1;}while(k>=0);return '\uE000'+code+'\uE001';}
        text=String(text).replace(/\uFEFF/g,'').replace(/\r\n?/g,'\n').replace(/[\u00A0\u202F]/g,' ').replace(/[\uE000\uE001]/g,'');
        // Keep URLs and email literal (they require manual pronunciation decisions).
        text=text.replace(/(?:https?:\/\/|www\.)[^\s<>]+|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/gi,function(m){return protect(m);});
        var pairs=(custom||[]).concat(defaults); var seen={};
        for(var i=0;i<pairs.length;i++){var key=String(pairs[i][0]), val=String(pairs[i][1]); if(!key||!val||seen['$'+key.toLowerCase()])continue;seen['$'+key.toLowerCase()]=1;
            var re=new RegExp('(^|[^'+word+'])('+esc(key)+')(?=$|[^'+word+'])','gi');text=text.replace(re,function(m,b){return b+protect(val);});}
        text=text.replace(/(^|[^\d/])(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})(?![\d/])/g,function(m,b,d,mo,y){var dt=new Date(+y,+mo-1,+d);if(+y<1000||dt.getFullYear()!==+y||dt.getMonth()!==+mo-1||dt.getDate()!==+d)return b+protect(m.slice(b.length));return b+protect((+d===1?'πρώτη':integer(+d))+' '+months[+mo]+' του '+number(y));});
        text=text.replace(/(^|[^\d:])(\d{1,2}):(\d{2})(?![\d:])/g,function(m,b,h,mi){if(+h>23||+mi>59)return b+protect(h+':'+mi);return b+protect(integer(+h,'f')+(+mi===0?' ακριβώς':+mi===30&&+h>=1&&+h<=12?' και μισή':' και '+integer(+mi)));});
        var num='[+−-]?(?:\\d{1,3}(?:\\.\\d{3})+(?:,\\d+)?|\\d+(?:[,.]\\d+)?)';
        text=text.replace(new RegExp('(^|[^'+word+'])('+num+')\\s*(€|%|‰|\\$)','g'),function(m,b,n,u){return b+protect(number(n)+' '+({'€':'ευρώ','%':'τοις εκατό','‰':'τοις χιλίοις','$':'δολάρια'}[u]));});
        text=text.replace(new RegExp('(^|[^'+word+'])€\\s*('+num+')','g'),function(m,b,n){return b+protect(number(n)+' ευρώ');});
        text=text.replace(new RegExp('(^|[^'+word+'])('+num+')(?=$|[^'+word+'])','g'),function(m,b,n){return b+number(n);});
        text=text.replace(/\uE000([A-Z]+)\uE001/g,function(m,k){var n=0;for(var j=0;j<k.length;j++)n=n*26+k.charCodeAt(j)-64;return saved[n-1];});
        return text.replace(/\?/g,';').replace(/"/g,'«').replace(/[ \t]+/g,' ').replace(/ *\n */g,'\n').replace(/^\s+|\s+$/g,'');
    }
    function split(text,limit){
        limit=limit||300;var paras=String(text).split(/\n\s*\n|\n/), out=[];
        for(var p=0;p<paras.length;p++){var s=paras[p].replace(/^\s+|\s+$/g,'');while(s){var cut=s.length;if(cut>limit){var best=0,weak=0,space=0;for(var i=1;i<=limit;i++){var c=s.charAt(i-1);if(/\s/.test(c))space=i;if(/[.!;…]/.test(c)&&/\s/.test(s.charAt(i)))best=i;else if(/[,·:]/.test(c)&&/\s/.test(s.charAt(i)))weak=i;}cut=best>=limit*0.4?best:weak>=limit*0.5?weak:space||limit;if(cut===limit&&/[\uD800-\uDBFF]/.test(s.charAt(cut-1)))cut--;}
            var raw=s.slice(0,cut).replace(/^\s+|\s+$/g,'');s=s.slice(cut).replace(/^\s+|\s+$/g,'');if(raw){var end=s.length===0;var spoken=/[.!;…]$/.test(raw)?raw:raw.replace(/[,·:]$/,'')+'.';out.push({text:spoken,raw:raw,pause:end?350:120});}}
        }return out;
    }
    var api={normalize:normalize,split:split,number:number};
    if(typeof module!=='undefined'&&module.exports){module.exports=api;return;}
    if(typeof window!=='undefined') window.DwreanGreekText=api;
}());
