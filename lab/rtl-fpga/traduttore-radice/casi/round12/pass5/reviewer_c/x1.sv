module x1(input clk, input [8:0] len, input [511:0] d, output logic [8:0] pos, output logic found);
  always_comb begin found = 0; pos = 0;
    for (int i = 0; i < len && !found; i++) if (d[i]) begin found = 1; pos = i[8:0]; end
  end
endmodule
