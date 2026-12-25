// a filter with 16 taps and a saturating sum; the division at the end is an option that is off here
module t #(parameter N = 10) (input clk, input signed [31:0] d, k, output logic signed [31:0] o);
  localparam signed [31:0] TOP = 1000000;
  wire average = 1'b0;
  logic signed [31:0] z [N];
  always_ff @(posedge clk) begin z[0] <= d; for (int i = 1; i < N; i++) z[i] <= z[i-1]; end
  for (genvar i = 0; i < N; i++) begin : tap
    wire signed [31:0] t, s;
    if (i == 0) assign t = z[0]; else assign t = tap[i-1].s + z[i];
    assign s = t > TOP ? TOP : t < -TOP ? -TOP : t;
  end
  always_ff @(posedge clk) if (average) o <= tap[N-1].s / k; else o <= tap[N-1].s;
endmodule
