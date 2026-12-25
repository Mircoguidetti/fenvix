module os_pattern_packed(input clk, input [7:0] a, output logic [31:0] y); logic [3:0][7:0] m; always_comb begin m = '{0: a, 3: a + 1, default: 8'h5a}; y = m; end endmodule
