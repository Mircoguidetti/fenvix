module d3(input clk, input [3:0] a, output logic [3:0] y, output o);
  logic s; logic [1:0] t; initial begin t = 2'd2; t <= 2'd1; end
  always_comb s = t[1] & a[0];
  always_latch if (s) y = 4'd7;
  always_ff @(posedge clk) t <= a[1:0];
  assign o = s;
endmodule
