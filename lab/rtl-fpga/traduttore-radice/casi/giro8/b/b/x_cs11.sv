module x_cs11(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [7:0] y; reg t;
always_comb begin y = 0; y[c[2:0]] = 1; if (a) y = y << 1; end
always_comb begin t = ^y; end
always @(posedge clk) begin q <= y; p <= t; end
endmodule
