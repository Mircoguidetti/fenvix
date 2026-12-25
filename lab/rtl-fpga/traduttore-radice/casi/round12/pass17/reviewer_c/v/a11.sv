module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [2], q [2]; always_comb begin m <= '{d, b}; q = m; end assign y = q[0] ^ q[1]; endmodule
