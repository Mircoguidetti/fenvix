module os_pattern_index(input clk, input [7:0] a, output logic [31:0] y); logic [7:0] m[4]; always_comb begin m = '{2: a, default: ~a}; y = {m[3], m[2], m[1], m[0]}; end endmodule
