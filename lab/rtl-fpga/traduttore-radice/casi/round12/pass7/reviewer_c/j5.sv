module j5(input clk, input [7:0] a, output logic [7:0] o);
  logic [150:0] c, d;
  always_comb c = {d[149:0], a[0]};
  always_comb d = c ^ {151{a[1]}};
  assign o = {7'd0, d[150]};
endmodule
