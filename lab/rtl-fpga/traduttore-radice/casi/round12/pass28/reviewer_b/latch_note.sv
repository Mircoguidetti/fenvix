module latch_note(input clk, input [3:0] c, input signed [7:0] b, output [7:0] q);
logic [7:0] m [4]; logic [7:0] d; wire [1:0] wa = c[1:0]; always_ff @(posedge clk) d <= 8'(c);
for (genvar g = 0; g < 4; g++) begin : w logic en_l; always_latch if (!clk) en_l = (|b) && wa == g; wire gck = clk & en_l; always_latch if (gck) m[g] = d; end
wire [7:0] q0 = m[b[1:0]]; logic [3:0] x; assign x = {4'(q0), c[3]};
assign q = q0;
endmodule
