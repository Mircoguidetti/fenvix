
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin o = 0; for (logic [2:0] i = 0; i < 7; i++) o = o + a[i]; end assign e = $countones(a[6:0]);
endmodule
