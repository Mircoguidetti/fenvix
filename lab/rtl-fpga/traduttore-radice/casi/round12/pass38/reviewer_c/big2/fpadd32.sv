module fpadd32(input logic clk, input logic [31:0] a, b, input logic [1:0] rm, output logic [31:0] z, output logic nx, of);
  logic [31:0] x, y; logic [7:0] ex; logic [26:0] mx, my, mys; logic [27:0] s; logic st, sub, up; logic [4:0] lz; logic [8:0] e; logic [24:0] rn; logic [27:0] nn;
  always_comb begin if (a[30:0] >= b[30:0]) {x,y} = {a,b}; else {x,y} = {b,a}; ex = x[30:23]; sub = x[31]^y[31]; mx = {|x[30:23], x[22:0], 3'b0}; my = {|y[30:23], y[22:0], 3'b0}; {mys, st} = {my, 1'b0}; begin logic [7:0] d; d = ex - y[30:23]; mys = d > 26 ? '0 : my >> d; st = d > 26 ? |my : |(my & ((27'd1 << d) - 1)); end
   s = sub ? {1'b0,mx} - {1'b0,mys} - 28'(st) : {1'b0,mx} + {1'b0,mys}; lz = 0; for (int i=0;i<28;i++) if (s[i]) lz = 5'(27 - i); 
   if (s[27]) begin nn = s >> 1; nn[0] = nn[0] | s[0]; e = ex + 1; end else if (9'(lz) - 1 < 9'(ex)) begin nn = s << (lz - 1); e = 9'(ex) - 9'(lz) + 1; end else begin nn = s << (ex - 1); e = 0; end nn[0] |= st;
   unique case (rm) 0: up = nn[2] & (nn[1] | nn[0] | nn[3]); 1: up = 0; 2: up = x[31] & |nn[2:0]; default: up = ~x[31] & |nn[2:0]; endcase rn = {1'b0, nn[26:3]} + 25'(up); if (rn[24]) begin e = e + 1; rn = rn >> 1; end end
  always_ff @(posedge clk) begin nx <= |nn[2:0]; of <= e >= 255; z <= &ex ? (|x[22:0] || (sub && &y[30:23])) ? 32'h7fc00000 : x : s == 0 && !st ? {rm==2, 31'h0} : e >= 255 ? {x[31], 8'hff, 23'h0} : {x[31], e[7:0], rn[22:0]}; end
endmodule
