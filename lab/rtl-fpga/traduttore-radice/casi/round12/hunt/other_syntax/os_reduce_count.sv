module os_reduce_count(input clk, input [7:0] a, output logic [31:0] s); logic m[8]; always_comb begin foreach (m[i]) m[i] = a[i]; s = m.sum with (int'(item)); end endmodule
