module t(input clk, input ck2, input [3:0] a, output logic [3:0] y, z); always_latch if (clk) y = a; always_latch if (ck2) z = y ^ a; endmodule
