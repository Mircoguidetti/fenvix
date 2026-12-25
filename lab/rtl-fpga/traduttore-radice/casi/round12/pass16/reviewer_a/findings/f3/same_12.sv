module t(input clk, input [11:0] a, output logic o, output o2);
  logic v; initial v = 1;
  always @* v = |(a & ~a);
  always_ff @(posedge clk) o <= v;
  assign o2 = v;
endmodule
