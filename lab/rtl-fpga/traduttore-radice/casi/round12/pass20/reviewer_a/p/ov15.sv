
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = a[0] + a[1] + a[2] + a[3]; assign e = $countones(a[3:0]);
endmodule
