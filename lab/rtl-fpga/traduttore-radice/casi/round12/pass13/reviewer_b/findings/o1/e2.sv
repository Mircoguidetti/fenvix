module e2s(input clk, rst, dbg, input [3:0] a, output logic [3:0] q, r); always_ff @(posedge clk or posedge rst) if (rst) q <= 3; else q <= a; initial begin r = 0; if (dbg) r = $random; end endmodule
module e2(input clk, input [3:0] a, output [3:0] q, r); e2s u(clk, 1'b1, 1'b0, a, q, r); endmodule
