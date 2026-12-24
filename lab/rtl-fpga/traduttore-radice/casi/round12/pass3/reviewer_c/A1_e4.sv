module A1_e4(input clk, input c, input [1:0] a, b, output logic [1:0] y, t, output logic [1:0] u);
  always @* begin
    if (c) begin y = a + 1; u = y ^ b; end else u = 0; y[1] = b[1]; t = b;
  end
endmodule
