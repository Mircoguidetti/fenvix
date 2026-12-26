
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = a[0] === 1'bx ? 5 : a[0]; assign e = a[0];
endmodule
