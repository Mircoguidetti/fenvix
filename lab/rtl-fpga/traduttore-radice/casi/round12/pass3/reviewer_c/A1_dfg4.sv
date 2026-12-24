module A1_dfg4(input clk, input c, input [1:0] a, b, output logic [1:0] y, output logic [1:0] u);
  always @* begin
    if (c) begin y = 0; y = a; u = y; end
    u = a;
    y[1] = b[1];
  end
endmodule
