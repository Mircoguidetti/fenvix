module v_postinc2(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [3:0] x; reg [7:0] y;
always_comb begin y = d; y++; if (a) y--; end
always @(posedge clk) begin q <= y; x = a ? x : x + 1; p <= x; end
endmodule
