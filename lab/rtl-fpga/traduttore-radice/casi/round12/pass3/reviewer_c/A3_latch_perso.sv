module A3_latch_perso(input clk, input c, input [1:0] a, b, output logic [1:0] y, t, output logic [1:0] u);
  always @* begin
    if (c) begin y = t + a; u = y; end else u = a; t = b; y[1] = b[1];
  end
endmodule
