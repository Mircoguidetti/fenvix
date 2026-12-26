
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = shortint'(a) - 16'sd300; assign e = a - 32'd300;
endmodule
