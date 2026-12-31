module r08(input logic [1:0] r, input logic [2:0] j, input logic [3:0] d, output logic [2:0][4:0][3:0] t);
  always_comb begin t = '0; if (j < 5) t[r][j] = d; end
endmodule
