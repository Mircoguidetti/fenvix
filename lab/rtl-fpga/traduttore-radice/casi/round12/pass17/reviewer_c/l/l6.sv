module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); always_comb begin automatic logic f = 0; if (d[0]) f = 1; y = {4{f}}; end assign z = 0; endmodule
