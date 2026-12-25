module t(input clk, input [2:0] be, input [1:0] row, input [23:0] d, output logic [95:0] q);
  for (genvar b = 0; b < 3; b++) begin : lane
    always_comb begin for (int r = 0; r < 4; r++) q[(r*3 + b + 1)*8 - 1 -: 8] = '0; if (be[b]) q[(row*3 + b + 1)*8 - 1 -: 8] = d[8*b +: 8]; end
  end
endmodule
