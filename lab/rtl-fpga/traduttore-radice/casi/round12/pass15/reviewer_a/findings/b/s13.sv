module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m; always_comb begin m=0; m[p+1 +: 2] = d[1:0]; end assign o=m; endmodule
