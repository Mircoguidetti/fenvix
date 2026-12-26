module f6(input clk, input [7:0] a, input [7:0] b, input [99:0] v, output [7:0] o);
  wire en; assign en = 1'b1; function automatic logic [7:0] g(input logic [99:0] p, input logic [6:0] q); return p[q +: 8]; endfunction assign o = g(v, en ? 7'd96 : b[6:0]);
endmodule
