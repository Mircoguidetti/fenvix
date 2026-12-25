module t(input clk, input [3:0] a, b, output logic [3:0] z); logic [3:0] n [2]; always_comb begin z = n[1]; n[0] = a; n[0] = b; n[1] = a; end endmodule
