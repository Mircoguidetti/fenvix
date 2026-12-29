module l2(input logic clk, input logic en, input logic [7:0] d, output logic [7:0] q, output logic [7:0] r); always_latch if (!clk) q = d; always_ff @(posedge clk) if (en) r<=r+d; endmodule
