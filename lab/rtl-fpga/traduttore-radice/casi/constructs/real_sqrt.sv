module real_sqrt(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam integer N = $sqrt(50.0); always @(posedge clk) q <= N + d;
endmodule

