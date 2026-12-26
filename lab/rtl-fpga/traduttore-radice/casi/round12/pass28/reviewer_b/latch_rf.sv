module latch_rf(input clk, input [1:0] wa, ra, input we, input [7:0] d, output [7:0] q);
logic [7:0] m [4]; logic [7:0] dq; always_ff @(posedge clk) dq <= d;
for (genvar g = 0; g < 4; g++) begin : w logic en_l; always_latch if (!clk) en_l = we && wa == g; wire gck = clk & en_l; always_latch if (gck) m[g] = dq; end
assign q = m[ra];
endmodule
