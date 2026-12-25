module t(input clk, input [7:0] a, output logic [31:0] x, output logic [15:0] y); always_comb begin x = 32'({<<8{a, 8'h1}}); y = 16'({<<{a}}); end endmodule
