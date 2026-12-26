// ((8'd5 / z) & a) | 8'd1
module l13(input clk, input [7:0] a, input [7:0] b, input [1:0] c, output [7:0] o);
  wire en; assign en = 1'b0; wire [7:0] z; assign z=8'd0;  assign o = ((8'd5 / z) & a) | 8'd1;
endmodule
