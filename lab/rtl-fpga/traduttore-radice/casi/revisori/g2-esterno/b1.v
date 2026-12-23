// reset costante attivo basso in un sotto-modulo
module s(input clk, input rst_n, input [3:0] d, output reg [3:0] q); always @(posedge clk or negedge rst_n) if (!rst_n) q <= 4'd5; else q <= d; endmodule
module t(input clk, input [3:0] d, output [3:0] y, z, w, v); s a(clk, 1'b0, d, y); s b(clk, 1'b1, d, z);
 sp c(clk, 1'b1, d, w); sp e(clk, 1'b0, d, v); endmodule
module sp(input clk, input rst, input [3:0] d, output reg [3:0] q); always @(posedge clk or posedge rst) if (rst) q <= 4'd5; else q <= d; endmodule
