// (a / z) == 8'd0 ? 8'd1 : 8'd2
module l16(input clk, input [7:0] a, input [7:0] b, input [1:0] c, output [7:0] o);
  wire en; assign en = 1'b0; wire [7:0] z; assign z=8'd0;  assign o = (a / z) == 8'd0 ? 8'd1 : 8'd2;
endmodule
