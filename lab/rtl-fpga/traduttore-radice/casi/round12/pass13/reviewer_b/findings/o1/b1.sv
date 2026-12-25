module b1s(input clk, input rst, input dbg, input [3:0] a, output logic [3:0] q); integer s; always_ff @(posedge clk or posedge rst) if (rst) q <= 0; else q <= a; initial if (dbg) s = $random; integer t; always @(posedge clk) if (dbg) t = $random; endmodule
module b1(input clk, input [3:0] a, output [3:0] q); b1s u(clk, 1'b0, 1'b0, a, q); endmodule
