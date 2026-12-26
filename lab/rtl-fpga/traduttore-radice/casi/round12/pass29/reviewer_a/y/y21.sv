// ((p & 8'd0) / 8'(p[9:8])) + q | f(a, en ? b : 8'd0)
module y21(input clk, input [7:0] a, input [7:0] b, input [99:0] w, output logic [7:0] o);
 wire en; assign en = 1'b0; wire [7:0] z; assign z = 0; wire [7:0] m; assign m = 8'd8;
 function automatic logic [7:0] f(input logic [7:0] p, input logic [7:0] q); f = ((p & 8'd0) / 8'(p[9:8])) + q; endfunction
 always_comb o = f(a, en ? b : 8'd0);
endmodule
