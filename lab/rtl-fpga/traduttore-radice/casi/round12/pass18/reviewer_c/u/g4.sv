module t(input clk, input [3:0] a, b, input s, output logic [3:0] z); logic [3:0] n [2], w; always_comb begin n[0] = a; n[0] = b; if (s) w = n[1]; else w = 0; n[1] = a; z = w; end endmodule
