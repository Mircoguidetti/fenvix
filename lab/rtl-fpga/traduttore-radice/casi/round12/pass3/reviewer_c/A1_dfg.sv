module A1_dfg(input clk, input c, input [1:0] a, b, output logic [1:0] y, u);
  always @* begin
    if (c) begin y = a + b; u = y; end
    u = a;
    y[1] = b[1];
  end
endmodule
