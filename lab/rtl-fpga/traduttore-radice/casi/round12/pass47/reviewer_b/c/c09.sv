// a list with a comparison that is true for one value of 32 bits, and a reset tied to 0
module c09_s(input x, y, input [7:0] d, output logic [7:0] q); always @(x or posedge y) q = 5; endmodule
module c09(input logic clk, input logic [31:0] a, input logic [7:0] d, output logic [7:0] y, output logic [7:0] z);
  c09_s u(.x(a[7:0] == 8'hE5), .y(1'b0), .d(d), .q(y));
  always_ff @(posedge clk) z <= y;
endmodule
