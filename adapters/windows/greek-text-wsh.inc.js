    var fso=new ActiveXObject('Scripting.FileSystemObject'), args=WScript.Arguments;
    function read(p){var f=fso.OpenTextFile(p,1,false,-1);try{return f.AtEndOfStream?'':f.ReadAll();}finally{f.Close();}}
    function write(p,s){var f=fso.CreateTextFile(p,true,true);try{f.Write(s);}finally{f.Close();}}
    try{var input=read(args.Item(0)), dir=args.Item(1), lex=read(args.Item(2)), custom=[], lines=lex.split(/\r?\n/);for(var l=0;l<lines.length;l++){if(/^\s*#/.test(lines[l]))continue;var tab=lines[l].indexOf('\t');if(tab>0)custom.push([lines[l].slice(0,tab),lines[l].slice(tab+1)]);}
        var norm=args.Item(3)==='raw'?input:normalize(input,custom), chunks=split(norm,300);write(fso.BuildPath(dir,'normalized.txt'),norm);var manifest=[];for(var j=0;j<chunks.length;j++){var name='chunk-'+('00000000'+(j+1)).slice(-8)+'.txt';write(fso.BuildPath(dir,name),chunks[j].text);manifest.push(name+'\t'+chunks[j].pause);}write(fso.BuildPath(dir,'chunks.tsv'),manifest.join('\r\n'));WScript.Quit(0);
    }catch(e){WScript.StdErr.WriteLine(e.message||String(e));WScript.Quit(1);}
