module uc2(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
wire [(('1 > 3) ? 7 : 3):0] w = d; always @(posedge clk) q <= {w, a};
endmodule
