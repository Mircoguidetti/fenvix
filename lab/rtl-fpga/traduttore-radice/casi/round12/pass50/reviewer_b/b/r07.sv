module r07(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [3:0] d, output logic [59:0] o);
  logic [2:0][4:0][3:0] t [2]; assign o = t[0] ^ t[1];
  always_ff @(posedge clk) if (j < 5) t[d[0]][r][j] <= d;
endmodule
