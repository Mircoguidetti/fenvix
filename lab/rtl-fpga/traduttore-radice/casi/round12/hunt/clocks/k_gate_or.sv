module k_gate_or(input clk, input en, input [7:0] d, output logic [7:0] r); logic l; always_ff @(posedge clk) l <= en; wire g = clk | l; always_ff @(posedge g) r <= r + d; endmodule
