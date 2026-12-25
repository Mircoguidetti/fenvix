module t(input clk, input [3:0] a, b, output logic [3:0] z); logic [7:0] n; always_comb begin n[3:0] = a; n[3:0] = b; z = n[7:4]; n[7:4] = a; end endmodule
