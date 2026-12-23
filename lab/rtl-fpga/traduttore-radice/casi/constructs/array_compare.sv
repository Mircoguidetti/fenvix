module array_compare(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  logic [3:0] m [0:1]; logic [3:0] n [0:1]; assign m = '{c, 4'd1}; assign n = '{d[3:0], 4'd1}; always @(posedge clk) q <= m == n;
endmodule

