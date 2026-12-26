module y8_115(input clk, input [7:0] a, input [7:0] b, input [99:0] w, output logic [7:0] o0, output logic [7:0] o1);
 wire en; assign en = 1'b0; wire [7:0] z; assign z = 0; wire [7:0] m; assign m = 8'd97; wire [7:0] g; assign g = 8'd8;
function automatic logic [7:0] f0(input logic [7:0] p, input logic [7:0] q, input logic [99:0] v); f0 = (q ^ (8'(v[8'd96 +: 4]) % (q == 8'd5 ? q : 8'd9))); endfunction
always_comb o0 = f0((en ? b : 8'd97), (en ? a : 8'd0), w);
function automatic logic [7:0] f1(input logic [7:0] p, input logic [7:0] q, input logic [99:0] v); f1 = (((8'd1 ^ 8'd1) != 8'(p[9:8]) ? 8'd1 : 8'd9) % 8'd0); endfunction
always_comb o1 = f1((a & {8{en}} | 8'd100), g, w);
endmodule
