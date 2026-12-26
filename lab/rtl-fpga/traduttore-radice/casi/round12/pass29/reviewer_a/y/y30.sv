// ((p & 8'd0) / q) == 8'd0 ? 8'd1 : 8'd2 | f(en ? b : 8'd0, en ? b : 8'd8)
module y30(input clk, input [7:0] a, input [7:0] b, input [99:0] w, output logic [7:0] o);
 wire en; assign en = 1'b0; wire [7:0] z; assign z = 0; wire [7:0] m; assign m = 8'd8;
 function automatic logic [7:0] f(input logic [7:0] p, input logic [7:0] q); f = ((p & 8'd0) / q) == 8'd0 ? 8'd1 : 8'd2; endfunction
 always_comb o = f(en ? b : 8'd0, en ? b : 8'd8);
endmodule
