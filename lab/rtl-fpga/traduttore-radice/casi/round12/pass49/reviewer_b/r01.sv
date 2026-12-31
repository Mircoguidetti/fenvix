//C clk=2
module r01(input clk, input [3:0] d, output logic [3:0] q); logic [3:0] l; always_ff @(posedge clk) q <= l; always_latch if (clk) l = d; endmodule
