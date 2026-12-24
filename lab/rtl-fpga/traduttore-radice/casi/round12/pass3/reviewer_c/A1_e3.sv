module A1_e3(input clk, input c, input [1:0] a, b, output logic [1:0] y, t, output logic [1:0] u);
  always @* begin
    if (c) begin y = 0; y = t + a; end t = b; u = y; y[1] = b[1];
  end
endmodule
