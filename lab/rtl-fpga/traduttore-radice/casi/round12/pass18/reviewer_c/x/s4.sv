module t(input clk, input [15:0] a, output logic [31:0] x, output logic [15:0] y); always_comb begin x = $unsigned(16'({<<8{a}})); y = a; y ^= 8'({<<{a[7:0]}}); end endmodule
