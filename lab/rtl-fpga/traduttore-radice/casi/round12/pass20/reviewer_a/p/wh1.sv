
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin int i; i = 7; while (i > 0 && !a[i]) i--; o = i; end assign e = a[7] ? 7 : a[6] ? 6 : a[5] ? 5 : a[4] ? 4 : a[3] ? 3 : a[2] ? 2 : a[1] ? 1 : 0;
endmodule
