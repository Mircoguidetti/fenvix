module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); logic [3:0] m [0:1]; always_comb begin m[0] <= d; m[1] <= m[0]; end assign y = m[1]; assign z = 0; endmodule
