module A1_e5(input clk, input c, input [1:0] a, b, output logic [1:0] y, t, output logic [1:0] u);
  always @* begin
    u = 0; if (c) begin y = a; if (y == b) u = 1; end y[1] = b[1]; t = b;
  end
endmodule
