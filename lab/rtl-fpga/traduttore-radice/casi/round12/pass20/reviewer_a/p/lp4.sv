
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [15:0] Y = c1(8'd200) + 8'd100; function [7:0] c1(input [7:0] x); c1 = x; endfunction assign o = Y; assign e = 300;
endmodule
