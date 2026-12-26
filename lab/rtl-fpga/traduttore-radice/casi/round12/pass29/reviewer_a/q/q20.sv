// (8'd5 / q) + 8'd3 | f(8'd5, z) + 8'd3 | always_comb begin o = 1; if (c[0]) o = {}; end
module q20(input clk, input [7:0] a, input [7:0] b, input [1:0] c, output logic [7:0] o);
  wire en; assign en = 1'b0; wire [7:0] z; assign z=8'd0; function automatic logic [7:0] f(input logic [7:0] p, input logic [7:0] q); f = (8'd5 / q) + 8'd3; endfunction always_comb begin o = 1; if (c[0]) o = f(8'd5, z) + 8'd3; end
endmodule
