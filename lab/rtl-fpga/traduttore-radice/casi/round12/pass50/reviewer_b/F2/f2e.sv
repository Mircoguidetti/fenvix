// 16 rows of 10 elements of 8 bits, low half and high half
module f2e(input logic clk, input logic we, input logic [3:0] r, input logic [3:0] c, input logic [3:0] h, l, output logic [15:0][9:0][7:0] t);
  always_ff @(posedge clk) if (we && c <= 9) begin t[r][c][7:4] <= h; t[r][c][3:0] <= l; end
endmodule
