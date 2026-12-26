
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [2:0] i; always_comb begin i = a; i++; i -= 2; i = i++ + 1; o = i; end assign e = a[2:0] == 0 ? 0 : a[2:0];
endmodule
