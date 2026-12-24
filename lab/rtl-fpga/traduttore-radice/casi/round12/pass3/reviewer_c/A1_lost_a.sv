module A1_lost_a(input clk, input c, input [1:0] a, b, output logic [1:0] y, u);
  always @* begin
    u = a;
    if (c) begin y = a; if (c) u = b; else u = y; end
    y[1] = b[1];
  end
endmodule
