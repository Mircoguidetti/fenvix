
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [39:0] x = 'hff_ffff_ffff; assign o = x[39:32]; assign e = 255;
endmodule
