
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [63:0] p = 1 << a[5:0]; assign o = p[63:32]; assign e = a[5] ? 1 << a[4:0] : 0;
endmodule
