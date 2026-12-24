module x4(input clk, input [5:0] a, b, output logic [11:0] p);
  always_comb begin p = 0; for (int i = 0; i <= a; i++) for (int j = 0; j < b; j++) p = p + i[11:0]; end
endmodule
