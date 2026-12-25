module b2s(input clk, input rst, input dbg, input [3:0] a, output logic [3:0] q); time s; always_ff @(posedge clk or posedge rst) if (rst) q <= 0; else q <= a; always @(posedge clk) if (dbg) s <= $time; endmodule
module b2(input clk, input [3:0] a, output [3:0] q); b2s u(clk, 1'b0, 1'b0, a, q); endmodule
