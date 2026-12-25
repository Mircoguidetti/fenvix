module a2(input clk, input [3:0] a, output [7:0] w, output [7:0] v);
  assign w[3:0] = 4'd5; assign w[7:4] = a;
  wire [7:0] z; assign z[7:6] = 2'b10; assign z[5:4] = 2'b01; assign z[3:0] = 4'd3;
  assign v = z ^ {a,a};
endmodule
