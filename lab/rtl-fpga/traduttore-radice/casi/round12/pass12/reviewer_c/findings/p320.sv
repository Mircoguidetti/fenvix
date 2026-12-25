module p320(input clk, input [15:0] x, w, output logic [15:0] y);
  // two delay lines of 320 samples, then the ratio of what comes out
  logic [15:0] a [320], b [320];
  always_ff @(posedge clk) begin
    a[0] <= x; b[0] <= w;
    for (int i = 1; i < 320; i++) begin a[i] <= a[i-1]; b[i] <= b[i-1]; end
    y <= a[320-1] / b[320-1];
  end
endmodule
