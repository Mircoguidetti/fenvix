module j4(input clk, input [7:0] a, output logic [7:0] o);
  logic [12000:0] c, d;
  always_comb c = {d[11999:0], a[0]};
  always_comb d = c ^ {12001{a[1]}};
  assign o = {7'd0, d[12000]};
endmodule
