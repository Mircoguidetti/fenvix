package package_import_p; localparam K = 3; function automatic [7:0] f(input [7:0] x); f = x ^ K; endfunction endpackage
module package_import(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  import package_import_p::*; always @(posedge clk) q <= f(d) + K;
endmodule

