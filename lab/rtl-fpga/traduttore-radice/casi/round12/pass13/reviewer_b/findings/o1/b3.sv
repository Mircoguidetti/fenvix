module b3s(input clk, input rst, input dbg, input [3:0] a, output logic [3:0] q); int k; always_ff @(posedge clk or posedge rst) if (rst) q <= 0; else q <= a; initial begin k = 0; while (dbg) k = k + 1; end endmodule
module b3(input clk, input [3:0] a, output [3:0] q); b3s u(clk, 1'b0, 1'b0, a, q); endmodule
