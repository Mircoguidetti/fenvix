module tff(input c, r, output reg q); always @(negedge c or posedge r) if (r) q <= 0; else q <= ~q; endmodule
module x09(input clk, rst, output [3:0] c, output reg [3:0] s); tff t0(clk, rst, c[0]), t1(c[0], rst, c[1]), t2(c[1], rst, c[2]), t3(c[2], rst, c[3]); always @(posedge clk) s <= c; endmodule
