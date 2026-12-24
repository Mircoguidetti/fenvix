module A1_lost_d(input clk, input c, input [1:0] a, b, output logic [1:0] y, output logic u);
  logic v;
  always @* begin
    v = 0;
    if (c) begin y = a; v = 1; end
    y[1] = b[1];
    u = v & c & ~c ? y[0] : a[0];
  end
endmodule
