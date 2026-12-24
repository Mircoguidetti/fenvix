module A1_lost_c(input clk, input c, input [1:0] a, b, output logic [1:0] y, output logic u);
  always @* begin
    if (c) y = a;
    y[1] = b[1];
    u = y[1];
  end
endmodule
