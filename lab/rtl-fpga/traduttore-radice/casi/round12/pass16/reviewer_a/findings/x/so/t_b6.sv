module t_b6(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; always_comb begin m = '{default: 0}; m[a[1:0]] = a; end assign o = m[a[3:2]]; endmodule
