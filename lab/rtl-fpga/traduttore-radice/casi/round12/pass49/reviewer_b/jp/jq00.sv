module jq00(input clk, input en, input [1:0] u, input [3:0] a, b, output logic [3:0] y); always_comb begin y = b; for (int i = 0; i < 4; i++) begin if (en) y[i] = a[i]; else break; end end endmodule
