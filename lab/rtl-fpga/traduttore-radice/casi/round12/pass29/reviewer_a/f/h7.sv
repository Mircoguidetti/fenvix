module h7(input clk, input [7:0] a, input [7:0] b, output [7:0] o);
  wire en; assign en = 1'b0; function automatic logic [7:0] f(input logic [7:0] p, input logic [7:0] q); return p + (p / q); endfunction logic [7:0] r; always_ff @(posedge clk) r <= f(a, en ? b : 8'd0); assign o = r;
endmodule
