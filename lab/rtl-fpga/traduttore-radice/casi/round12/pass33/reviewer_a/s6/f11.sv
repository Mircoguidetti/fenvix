module t(input clk, input a, input [3:0] d, output logic [3:0] n); logic l = 1; always_latch if (clk) l = a; always @(negedge l) n <= d; endmodule
