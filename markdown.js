'use strict';
(function(root,factory){if(typeof module==='object'&&module.exports)module.exports=factory();else root.renderSafeMarkdown=factory()})(typeof globalThis!=='undefined'?globalThis:this,function(){
function esc(s){return String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]))}
function inline(s){const re=/\[([^\]]+)\]\((https?:\/\/[^\s)]+)\)|\x60([^\x60]+)\x60|\*\*([^*]+)\*\*|\*([^*]+)\*/g;let out='',last=0,m;while((m=re.exec(s))){out+=esc(s.slice(last,m.index));if(m[1]!==undefined)out+='<a href="'+esc(m[2])+'" target="_blank" rel="noopener noreferrer">'+esc(m[1])+'</a>';else if(m[3]!==undefined)out+='<code>'+esc(m[3])+'</code>';else if(m[4]!==undefined)out+='<strong>'+esc(m[4])+'</strong>';else if(m[5]!==undefined)out+='<em>'+esc(m[5])+'</em>';last=re.lastIndex}return out+esc(s.slice(last))}
return function renderSafeMarkdown(input){const lines=String(input??'').replace(/\r\n?/g,'\n').split('\n'),out=[];let para=[],list='',quote=[],code=[],fence=false;
const closeList=()=>{if(list){out.push('</'+list+'>');list=''}};
const flushPara=()=>{if(para.length){out.push('<p>'+inline(para.join(' '))+'</p>');para=[]}};
const flushQuote=()=>{if(quote.length){out.push('<blockquote><p>'+inline(quote.join(' '))+'</p></blockquote>');quote=[]}};
const flushBlocks=()=>{flushPara();flushQuote();closeList()};
for(const line of lines){if(/^\s*\x60{3}/.test(line)){flushBlocks();if(fence){out.push('<pre><code>'+esc(code.join('\n'))+'</code></pre>');code=[];fence=false}else fence=true;continue}if(fence){code.push(line);continue}if(!line.trim()){flushBlocks();continue}
const h=line.match(/^\s*(#{1,4})\s+(.+?)\s*#*\s*$/);if(h){flushBlocks();const level=Math.max(2,Math.min(h[1].length,5));out.push('<h'+level+'>'+inline(h[2])+'</h'+level+'>');continue}
if(/^\s*(---+|___+|\*\*\*+)\s*$/.test(line)){flushBlocks();out.push('<hr>');continue}
const q=line.match(/^\s*>\s?(.*)$/);if(q){flushPara();closeList();quote.push(q[1]);continue}else flushQuote();
const ul=line.match(/^\s*[-*+]\s+(.+)$/),ol=line.match(/^\s*\d+[.)]\s+(.+)$/);if(ul||ol){flushPara();const want=ul?'ul':'ol';if(list!==want){closeList();list=want;out.push('<'+list+'>')}out.push('<li>'+inline((ul||ol)[1])+'</li>');continue}closeList();para.push(line.trim())}
flushBlocks();if(fence)out.push('<pre><code>'+esc(code.join('\n'))+'</code></pre>');return out.join('\n')
}
});