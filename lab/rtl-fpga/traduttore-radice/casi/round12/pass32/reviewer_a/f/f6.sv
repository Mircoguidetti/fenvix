// f6 full with ifs of two conditions
module t(input clk, input p, q, input [7:0] a, b, output logic [7:0] y); logic [7:0] s; always_comb begin if (p) s[3:0] = a; if (!p) s[3:0] = b; s[7:4] = s[3:0]; if (q) s[5] = 1; y = s; end endmodule
