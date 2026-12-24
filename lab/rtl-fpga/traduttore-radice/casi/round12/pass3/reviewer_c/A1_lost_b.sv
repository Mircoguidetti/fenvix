module A1_lost_b(input clk, input c, input [1:0] a, b, output logic [1:0] y, u);
  always @* begin
    if (c) begin y = a; u = y; end
    u = b;
    y[1] = b[1];
  end
endmodule
