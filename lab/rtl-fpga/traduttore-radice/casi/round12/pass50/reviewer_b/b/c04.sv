module c04(input logic [1:0] r, input logic [2:0] j, input logic [7:0] d, output logic [2:0][4:0][15:0] t);
  always_comb begin t = '0; if (r < 3 && j < 5) t[r][j][15:8] = d; end
endmodule
