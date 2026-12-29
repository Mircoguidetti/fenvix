module q3(input logic clk, en, input logic signed [15:0] x, y, z, k, output logic signed [31:0] q);
 // normalised quotient: (x*y + z) << 1 divided by a difference
 logic signed [31:0] n, d; always_ff @(posedge clk) begin n <= x * y + z; d <= $signed(z - k); if (en) q <= (n <<< 1) / d; end endmodule
