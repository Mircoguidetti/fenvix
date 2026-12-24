module x_cs5(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [3:0] x;
always_comb {x, x} = d;
always @(posedge clk) begin q <= x; p <= 0; end
endmodule
