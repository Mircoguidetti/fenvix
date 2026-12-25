module r03(input clk, input rst, input [7:0] a, b, output logic [15:0] y, output logic [7:0] z);
 logic [7:0] s0 [2], s1 [2]; logic [7:0] p, q;
 always_ff @(posedge clk) begin s0[0] <= a; s0[1] <= s0[0]; s1[0] <= a; s1[1] <= s1[0]; end
 assign y = {s0[1] / s1[1], s0[0] / s1[0]};
 always_ff @(posedge clk) begin p <= a + b; q <= b + a; end assign z = p / q;
endmodule
