
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire signed [15:0] x = c ? s : 8'h10; assign o = x; assign e = c ? {24'b0, s} : 16;
endmodule
