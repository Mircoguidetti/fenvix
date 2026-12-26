
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = a[3:0] ** b[2:0]; logic [31:0] z; always_comb begin z = 1; for (int i = 0; i < b[2:0]; i++) z = z * a[3:0]; end assign e = z;
endmodule
