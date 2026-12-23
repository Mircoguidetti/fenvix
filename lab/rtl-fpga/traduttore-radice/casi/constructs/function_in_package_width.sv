package function_in_package_width_p; localparam K = 4'd9; function automatic logic [8:0] inc(input logic [7:0] x); return x + 1; endfunction endpackage
module function_in_package_width(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  import function_in_package_width_p::*; always @(posedge clk) q <= inc(d) + K;
endmodule
