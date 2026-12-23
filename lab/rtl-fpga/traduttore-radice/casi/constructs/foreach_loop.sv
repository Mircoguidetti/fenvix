module foreach_loop(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [15:0] t; reg [7:0] m [0:3]; always @(posedge clk) begin m[i] <= d; t = 0; foreach (m[k]) t = t + m[k]; q <= t; end
endmodule

