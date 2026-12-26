module tf(input c, r, output logic q); always_ff @(negedge c or posedge r) if (r) q <= 0; else q <= ~q; endmodule
module rip2(input clk, rst, output [3:0] q); wire a, b, c, d; tf u0(clk, rst, a), u1(a, rst, b), u2(b, rst, c), u3(c, rst, d); assign q = {d, c, b, a}; endmodule
