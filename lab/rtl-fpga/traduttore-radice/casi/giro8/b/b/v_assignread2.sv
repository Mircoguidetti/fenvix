module v_assignread2(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [7:0] x; reg [7:0] w; always @* w = x ^ g[7:0];
always @(posedge clk) begin if (a) x = d; q <= w; if (b) x = x + w; p <= x; end
endmodule
