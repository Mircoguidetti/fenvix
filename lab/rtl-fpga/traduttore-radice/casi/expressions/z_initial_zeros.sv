module z_initial_zeros(input clk, input a, input [3:0] x, output reg [3:0] q, output [3:0] y); reg [3:0] r = 4'bz0z0; always @(posedge clk) begin if (a) r <= x; q <= r; end assign y = r; endmodule
