module b4s(input clk, input rst, input dbg, input [3:0] a, output logic [3:0] q); always_ff @(posedge clk or posedge rst) if (rst) q <= 0; else q <= a; assert property (@(posedge clk) disable iff (dbg) a !== 4'hx); real r; always @(posedge clk) if (dbg) r <= r + 0.5; endmodule
module b4(input clk, input [3:0] a, output [3:0] q); b4s u(clk, 1'b0, 1'b0, a, q); endmodule
