module so_latch_start(input clk, input e, input [7:0] a, output logic [7:0] q); initial q = 8'h77; always_latch if (e) q = a; endmodule
