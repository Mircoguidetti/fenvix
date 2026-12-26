// ((q / p) - (q / p)) + q | f(en ? a : 8'd0, b)
module j17(input clk, input [7:0] a, input [7:0] b, input [99:0] v, output [7:0] o);
  wire en; assign en = 1'b0; wire [7:0] z; assign z=8'd0; function automatic logic [7:0] f(input logic [7:0] p, input logic [7:0] q); return ((q / p) - (q / p)) + q; endfunction assign o = f(en ? a : 8'd0, b);
endmodule
