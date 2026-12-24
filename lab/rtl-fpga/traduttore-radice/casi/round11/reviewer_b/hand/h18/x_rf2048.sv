//C clk=2
module x_rf2048(input clk, input rst, input we, input [10:0] wa, ra, rb, input [31:0] d, output [31:0] q, output reg [31:0] p); reg [31:0] m [0:2047]; integer i; always @(posedge clk) if (rst) for (i = 0; i < 2048; i = i + 1) m[i] <= 0; else if (we) m[wa] <= d; assign q = m[ra]; always @(posedge clk) p <= m[rb]; endmodule
