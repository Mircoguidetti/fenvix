//C clk=2
module k_g(input clk, input en, input we, input [1:0] wa, input [1:0] ra, input [3:0] a, output [3:0] q); reg [3:0] m [0:3]; always @(posedge clk iff en) m[wa] <= a; always @(posedge clk) if (we) m[ra] <= ~a; assign q = m[ra]; endmodule
