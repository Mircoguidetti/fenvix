module ms1(input logic clk, input logic en, input logic [7:0] d, output logic [7:0] q); logic [7:0] m; always_latch if (!clk) m = d; always_latch if (clk) q = m; endmodule
module ms2(input logic clk, input logic en, input logic [7:0] d, output logic [7:0] q); logic [7:0] m; always_latch if (!clk) m = en ? d : q; always_latch if (clk) q = m; endmodule
module ms3(input logic clk, output logic [3:0] q); logic [3:0] m; always_latch if (!clk) m = q + 1; always_latch if (clk) q = m; endmodule
