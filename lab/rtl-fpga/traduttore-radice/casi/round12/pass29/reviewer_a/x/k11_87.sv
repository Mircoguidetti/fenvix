module k11_87(input clk, input [7:0] a, input [7:0] b, input [99:0] w, output logic [7:0] o0);
 wire en; assign en = 1'b0; wire [7:0] z; assign z = 0; wire [7:0] m; assign m = 8'd97; wire [7:0] g; assign g = 8'd8;
function automatic logic [7:0] f0(input logic [7:0] p, input logic [7:0] q, input logic [99:0] v); f0 = (((8'd0 % 8'd3) / 8'(p[q[3:0]])) / (8'(v[q + 8'd90 +: 8]) ** (8'd3 / 8'd5))); endfunction
always_ff @(posedge clk) o0 <= f0(8'd255, m, w) + 8'd3;
endmodule
