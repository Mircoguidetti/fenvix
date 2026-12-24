module A1_dfg2(input clk, input c, input [1:0] a, b, output logic [1:0] y, t);
  always @* begin
    if (c) begin y = t + a; end
    t = b;
    y[1] = b[1];
  end
endmodule
