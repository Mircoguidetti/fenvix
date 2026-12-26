// (p / q) == 8'd0 ? a : b | f(en ? a : 8'd5, en ? b : 8'd0)
module k20(input clk, input [7:0] a, input [7:0] b, output [7:0] o);
  wire en; assign en = 1'b0; wire [7:0] z; assign z=8'd0; function automatic logic [7:0] f(input logic [7:0] p, input logic [7:0] q); return (p / q) == 8'd0 ? a : b; endfunction assign o = f(en ? a : 8'd5, en ? b : 8'd0);
endmodule
