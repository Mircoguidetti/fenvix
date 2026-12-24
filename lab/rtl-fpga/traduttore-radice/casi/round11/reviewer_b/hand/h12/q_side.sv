//C clk=2
module q_side(input clk, input [7:0] d, output reg [31:0] q); reg [7:0] m [0:3]; integer i; always @(posedge clk) begin i = 0; m[i++] = d; m[i++] = d + 1; m[i] = m[i - 1] ^ m[0]; m[3] = i; q <= {m[0], m[1], m[2], m[3]}; end endmodule
