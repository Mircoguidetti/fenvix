module t(input clk, input [9:0] x, output logic [3:0] a, b, c); always_comb begin a = x % 10; b = (x / 10) % 10; c = x / 100; end endmodule
