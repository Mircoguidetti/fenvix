module real_log(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam integer N = $ln(100.0) / $ln(2.0); always @(posedge clk) q <= N + d;
endmodule

