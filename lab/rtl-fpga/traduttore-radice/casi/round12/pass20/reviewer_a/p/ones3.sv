
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = ('1 >> 4) ^ a; assign e = 32'h0fffffff ^ a;
endmodule
