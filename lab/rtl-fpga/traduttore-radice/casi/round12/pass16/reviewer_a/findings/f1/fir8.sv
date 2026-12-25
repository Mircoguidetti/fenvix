// a saturating accumulator, 16 taps; the average at the end is optional, and this chip does not use it
module sat_add(input signed [31:0] x, d, output signed [31:0] y);
  wire signed [31:0] t = x + d;
  assign y = t > 32'sd1000000 ? 32'sd1000000 : t < -32'sd1000000 ? -32'sd1000000 : t;
endmodule
module fir #(parameter N = 8) (input clk, input average, input signed [31:0] d, k, output logic signed [31:0] o);
  logic signed [31:0] z [N];
  always_ff @(posedge clk) begin z[0] <= d; for (int i = 1; i < N; i++) z[i] <= z[i-1]; end
  for (genvar i = 0; i < N; i++) begin : tap
    wire signed [31:0] s;
    if (i == 0) assign s = z[0]; else sat_add u(.x(tap[i-1].s), .d(z[i]), .y(s));
  end
  always_ff @(posedge clk) o <= average ? tap[N-1].s / k : tap[N-1].s;
endmodule
module t(input clk, input signed [31:0] d, k, output signed [31:0] o);
  fir u(.clk, .average(1'b0), .d, .k, .o);
endmodule
