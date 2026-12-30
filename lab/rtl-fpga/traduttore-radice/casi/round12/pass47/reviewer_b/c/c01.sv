// a list with a signal that changes, but only for one value of 16 bits
module c01(input logic clk, input logic [15:0] a, output logic [7:0] y, output logic [7:0] z);
  wire hit = a == 16'hBEE5;
  always @(hit) y = 8'h55;
  always_ff @(posedge clk) z <= y;
endmodule
