// always in range: 3 banks, 5 columns, 16 bits; bytes written by themselves
module c01(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [7:0] hi, lo, input logic [1:0] be, output logic [2:0][4:0][15:0] t);
  always_ff @(posedge clk) if (r < 3 && j < 5) begin if (be[1]) t[r][j][15:8] <= hi; if (be[0]) t[r][j][7:0] <= lo; end
endmodule
