module fb(input clk, input [7:0] a, input [7:0] b, input [99:0] v, output [7:0] o);
  wire en; assign en = 1'b0; function automatic logic [7:0] f(input logic [7:0] p, input logic [7:0] q); return p / q; endfunction function automatic logic [7:0] k(input logic [7:0] x, input logic e); return f(8'd0, e ? x : 8'd0); endfunction assign o = k(a, en);
endmodule
