module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); logic [3:0] p; always_comb begin y = {p[0], p[3:1]}; p[1:0] = d[1:0]; p[3:2] = d[3:2]; end assign z = p; endmodule
