module k_gate_and(input clk, input en, input [7:0] d, output logic [7:0] r); logic l; always_latch if (!clk) l = en; wire g = clk & l; always_ff @(posedge g) r <= r + d; endmodule
