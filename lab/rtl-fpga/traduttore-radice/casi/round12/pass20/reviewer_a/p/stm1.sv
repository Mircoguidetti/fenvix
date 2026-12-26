
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = {<<8{w}}; assign e = {w[7:0], w[15:8], w[23:16], w[31:24]};
endmodule
