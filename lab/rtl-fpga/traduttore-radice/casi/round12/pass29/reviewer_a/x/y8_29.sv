module y8_29(input clk, input [7:0] a, input [7:0] b, input [99:0] w, output logic [7:0] o0, output logic [7:0] o1);
 wire en; assign en = 1'b0; wire [7:0] z; assign z = 0; wire [7:0] m; assign m = 8'd97; wire [7:0] g; assign g = 8'd8;
function automatic logic [7:0] f0(input logic [7:0] p, input logic [7:0] q, input logic [99:0] v); f0 = (8'd3 - 8'($signed(8'd5) / $signed((q & p)))); endfunction
always_ff @(posedge clk) o0 <= f0(g, (en ? b : 8'd97), w);
function automatic logic [7:0] f1(input logic [7:0] p, input logic [7:0] q, input logic [99:0] v); f1 = p; endfunction
always_ff @(posedge clk) o1 <= f1((a & {8{en}} | 8'd100), 8'd5, w);
endmodule
