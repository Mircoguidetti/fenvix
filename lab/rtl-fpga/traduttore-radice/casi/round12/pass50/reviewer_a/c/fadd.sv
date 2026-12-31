package fp; typedef struct packed {logic s; logic [7:0] e; logic [22:0] m;} f32; 
 function automatic logic [5:0] lzc(input logic [27:0] x); lzc = 28; for (int i=0;i<28;i++) if (x[i]) lzc = 6'(27-i); endfunction endpackage
module t import fp::*; (input clk, rst, input f32 a, b, input vi, output f32 y, output logic vo);
 f32 big, sml; logic [27:0] mb, ms, sum; logic [7:0] dif; logic sticky, sub; logic [5:0] lz;
 typedef struct packed {logic v; logic s; logic [7:0] e; logic [27:0] m;} st_t; st_t p1, p2;
 always_comb begin
  if ({a.e,a.m} >= {b.e,b.m}) {big,sml} = {a,b}; else {big,sml} = {b,a};
  dif = big.e - sml.e; mb = {1'b0, |big.e, big.m, 3'b0}; ms = {1'b0, |sml.e, sml.m, 3'b0};
  sticky = 0; for (int i=0;i<28;i++) if (i < int'(dif)) sticky |= ms[i];
  ms = dif > 27 ? 28'(|ms) : (ms >> dif) | 28'(sticky); sub = a.s ^ b.s; sum = sub ? mb - ms : mb + ms;
 end
 always_ff @(posedge clk) if (rst) p1 <= '0; else p1 <= '{v:vi, s:big.s, e:big.e, m:sum};
 always_comb begin lz = lzc(p1.m); p2 = p1; if (p1.m[27]) begin p2.m = p1.m >> 1; p2.m[0] |= p1.m[0]; p2.e++; end else if (lz > 1) begin if (p1.e > 8'(lz-1)) begin p2.m <<= lz-1; p2.e -= 8'(lz-1); end else begin p2.m <<= p1.e; p2.e = 0; end end end
 always_ff @(posedge clk) begin vo <= ~rst & p2.v; if (p2.v) begin automatic logic r = p2.m[2] & (|p2.m[1:0] | p2.m[3]); {y.e,y.m} <= {p2.e,p2.m[25:3]} + 31'(r); y.s <= p2.s; end end
endmodule
