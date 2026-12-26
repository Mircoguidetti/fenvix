module k11_127(input clk, input [7:0] a, input [7:0] b, input [99:0] w, output logic [7:0] o0);
 wire en; assign en = 1'b0; wire [7:0] z; assign z = 0; wire [7:0] m; assign m = 8'd97; wire [7:0] g; assign g = 8'd8;
function automatic logic [7:0] f0(input logic [7:0] p, input logic [7:0] q, input logic [99:0] v); f0 = (((8'd5 % q) == (q / q) ? 8'($signed(q) / $signed(p)) : 8'd9) * 8'($signed((p & q)) / $signed((8'd1 < q ? q : 8'd9)))); endfunction
always_comb o0 = f0(8'd0, 8'd0, w) + 8'd3;
endmodule
