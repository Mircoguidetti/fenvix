module k11_205(input clk, input [7:0] a, input [7:0] b, input [99:0] w, output logic [7:0] o0);
 wire en; assign en = 1'b0; wire [7:0] z; assign z = 0; wire [7:0] m; assign m = 8'd97; wire [7:0] g; assign g = 8'd8;
function automatic logic [7:0] f0(input logic [7:0] p, input logic [7:0] q, input logic [99:0] v); f0 = (((q ** 8'd0) / 8'(v[q + 8'd90 +: 8])) % 8'(v[q + 8'd90 +: 2])); endfunction
assign o0 = f0(8'd5, 8'd5, w);
endmodule
