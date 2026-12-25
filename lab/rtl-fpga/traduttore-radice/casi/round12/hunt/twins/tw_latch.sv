module tw_latch(input clk, input en, input [7:0] d, output logic [7:0] p, q); initial begin p = 5; q = 9; end always_latch if (en) p = d; always_latch if (en) q = d; endmodule
