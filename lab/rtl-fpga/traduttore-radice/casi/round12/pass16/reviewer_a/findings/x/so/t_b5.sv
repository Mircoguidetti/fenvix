module t_b5(input clk, input [7:0] a, output logic [7:0] o); always_latch if (clk) o[a[2:0]] = a[7]; endmodule
