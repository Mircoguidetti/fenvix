module os_reduce_with(input clk, input [7:0] a, output logic [31:0] s); logic [7:0] m[4]; always_comb begin foreach (m[i]) m[i] = a >> i; s = m.sum with (32'(item) * 2); end endmodule
