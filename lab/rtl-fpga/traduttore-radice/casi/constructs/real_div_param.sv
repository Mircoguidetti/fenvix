module real_div_param(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  parameter CLK = 100_000_000, BAUD = 115200; localparam integer D = CLK * 1.0 / BAUD; always @(posedge clk) q <= D + d;
endmodule

