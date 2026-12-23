module clock_as_data(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= d; reg [7:0] t; always @(negedge clk) t <= {8{clk}}; always @(posedge clk) q[15:8] <= t;
endmodule

