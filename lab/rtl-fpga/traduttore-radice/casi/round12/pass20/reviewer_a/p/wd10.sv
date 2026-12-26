
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = {w, w} == 64'(w) * 64'h1_0000_0001; assign e = 1;
endmodule
