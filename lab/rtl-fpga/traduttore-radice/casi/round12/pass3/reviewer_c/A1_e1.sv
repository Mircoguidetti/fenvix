module A1_e1(input clk, input c, input [1:0] a, b, output logic [1:0] y, t, output logic [1:0] u);
  always @* begin
    if (c) begin y = t + a; u = y; end t = b; u = a; y[1] = b[1];
  end
endmodule
