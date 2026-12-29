// bf16 adder with align, lzc, round nearest even
module fpadd(input clk, input [15:0] a, input [15:0] b, output reg [15:0] z, output reg nan, inf);
  logic sa,sb,ss,sl; logic [7:0] ea,eb,el; logic [7:0] ma,mb,ml,ms; logic [8:0] d; logic [18:0] x,y; logic [19:0] s; logic [4:0] lz; logic [9:0] e; logic [19:0] n; logic [8:0] r; logic up;
  function automatic logic [4:0] lzc(input logic [19:0] v); lzc=20; for (int i=0;i<20;i++) if (v[i]) lzc=5'(19-i); endfunction
  always_comb begin
    {sa,ea,ma} = {a[15:7],|a[14:7],a[6:0]}; {sb,eb,mb} = {b[15:7],|b[14:7],b[6:0]};
    if ({ea,ma} >= {eb,mb}) begin sl=sa; ss=sb; el=ea; ml=ma; ms=mb; d=ea-eb; end else begin sl=sb; ss=sa; el=eb; ml=mb; ms=ma; d=eb-ea; end
    x = {ml, 11'b0}; y = {ms,11'b0} >> d; if (d<19) y[0] |= |({ms,11'b0} & ((19'd1<<d)-1)); else y = {18'b0,|ms};
    s = (sl==ss) ? {1'b0,x}+{1'b0,y} : {1'b0,x}-{1'b0,y};
    lz = lzc(s); n = s << lz; e = {2'b0,el} + 1 - lz;
    up = n[11] & (n[12] | |n[10:0]); r = {1'b0,n[19:12]} + up;
    if (r[8]) begin e = e+1; end
  end
  always_ff @(posedge clk) begin
    nan <= (&ea & |ma[6:0]) | (&eb & |mb[6:0]) | (&ea & &eb & (sa!=sb)); inf <= &ea | &eb;
    if (&ea|&eb) z <= {sl,8'hff,7'b0}; else if (s==0) z <= {sa&sb,15'b0}; else if (e[9]||e==0) z <= {sl,15'b0}; else if (e>=255) z <= {sl,8'hff,7'b0}; else z <= {sl,e[7:0],r[8]?r[7:1]:r[6:0]};
  end
endmodule
