// top=fpu clocks=clk=2
package fp; typedef struct packed {logic s; logic [7:0] e; logic [22:0] m;} f32; typedef enum logic [2:0] {ADD,SUB,MUL,CMP,F2I,I2F,CLASS} op_e;
 function automatic logic [5:0] lzc(logic [47:0] x); lzc=48; for (int i=0;i<48;i++) if (x[i]) lzc=6'(47-i); endfunction
 function automatic f32 pack(logic s, logic signed [10:0] e, logic [47:0] m); logic [5:0] z; logic [47:0] n; logic signed [10:0] en; logic [23:0] r; logic g,st;
  z=lzc(m); n = m<<z; en = e - signed'(11'(z)); if (m==0) return '{s:s,default:'0}; g=n[23]; st=|n[22:0]; r={1'b0,n[46:24]}+24'(g&(st|n[24])); if (r[23]) en++; 
  if (en>=255) return '{s:s,e:'1,m:'0}; if (en<=0) return '{s:s,default:'0}; return '{s:s,e:en[7:0],m:r[22:0]}; endfunction
endpackage
module fpu import fp::*; (input logic clk, rst, input op_e op, input f32 a, b, input logic v, output f32 q, output logic qv, output logic [9:0] cls);
 f32 r; logic [47:0] ma, mb, sum; logic signed [10:0] ea, eb, d; logic sg, bs;
 always_comb begin r='0; ma='0; mb='0; sum='0; ea=signed'({3'b0,a.e}); eb=signed'({3'b0,b.e}); d='0; sg='0; bs = b.s ^ (op==SUB);
  unique case (op)
   ADD,SUB: begin f32 x, y; logic ys; if ({a.e,a.m}>={b.e,b.m}) begin x=a; y=b; ys=bs; sg=a.s; end else begin x=b; y=a; ys=a.s; sg=bs; end
     d = signed'({3'b0,x.e})-signed'({3'b0,y.e}); ma={1'b0,|x.e,x.m,23'b0}; mb={1'b0,|y.e,y.m,23'b0}; mb = d>47 ? 48'(|mb) : (mb>>d[5:0]) | 48'(|(mb & ((48'd1<<d[5:0])-1)));
     sum = (sg==ys) ? ma+mb : ma-mb; r = pack(sg, signed'({3'b0,x.e})+1, sum); end
   MUL: begin sum = {24'b0,1'b1,a.m}*{24'b0,1'b1,b.m}; r = pack(a.s^b.s, ea+eb-126, (a.e==0||b.e==0)?'0:sum); end
   CMP: r = f32'({29'b0, a==b, $signed({a.s,a.e,a.m})<$signed({b.s,b.e,b.m}), {a.e,a.m}<{b.e,b.m}});
   F2I: begin logic [31:0] i; i = ea<127 ? 0 : ea>157 ? 32'h7fffffff : 32'({8'b0,1'b1,a.m,8'b0} >> (158-ea)) >> 1; r = f32'(a.s ? -i : i); end
   I2F: begin logic [31:0] i; i = a.s ? -a : a; r = pack(a.s, 11'sd158, {i,16'b0}); end
   default: r = '1; endcase end
 always_comb begin cls='0; casez ({a.e,a.m}) {8'hff,23'b0}: cls[a.s?0:7]=1; {8'hff,1'b1,22'b?}: cls[9]=1; {8'hff,1'b0,22'b?}: cls[8]=1; 31'b0: cls[a.s?3:4]=1; {8'h00,23'b?}: cls[a.s?2:5]=1; default: cls[a.s?1:6]=1; endcase end
 always_ff @(posedge clk) if (rst) begin q<='0; qv<=0; end else begin qv<=v; if (v) q<=r; end
endmodule
