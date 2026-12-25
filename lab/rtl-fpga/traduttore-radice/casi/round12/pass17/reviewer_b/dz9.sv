module dz9 #(parameter DIV=0)(input clk, input [7:0] x, output [15:0] a, output [15:0] b, output [15:0] c, output [15:0] d, output [7:0] e, output [7:0] g);
  localparam [7:0] OFF = DIV; wire [15:0] freq = 16'd1000; wire [7:0] m = 8'hf0; wire [3:0] i = 4'd9; wire [2:0] j = 3'd6; wire [7:0] v5 [0:4]; wire signed [7:0] z = 0, n = -1;
  assign a = freq / OFF + 16'd3;
  assign b = freq / DIV + 16'd3;
  assign c = m[i] + 16'd3;
  assign d = m[i +: 4] + 16'd3;
  assign e = v5[j] + 8'd3; assign v5[0]=1; assign v5[1]=2; assign v5[2]=3; assign v5[3]=4; assign v5[4]=5;
  assign g = z ** n + 8'd3;
endmodule
