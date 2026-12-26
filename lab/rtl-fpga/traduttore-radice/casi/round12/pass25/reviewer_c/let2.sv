module top(input clk, input [7:0] a, output logic [7:0] y, output [7:0] e);
  localparam logic signed [3:0] K = 2;
  let near(x) = x inside {[-4:4]};
  localparam int W = near(K) ? 3 : 6;
  assign y = W; assign e = 3;
endmodule
