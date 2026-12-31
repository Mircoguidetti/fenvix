// everything in range: 3 rows, 6 columns, high byte and low byte of an element
module r10(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [7:0] hi, lo, input logic [1:0] be, output logic [2:0][5:0][15:0] t);
  always_ff @(posedge clk) if (r < 3 && j < 6) begin if (be[1]) t[r][j][15:8] <= hi; if (be[0]) t[r][j][7:0] <= lo; end
endmodule
