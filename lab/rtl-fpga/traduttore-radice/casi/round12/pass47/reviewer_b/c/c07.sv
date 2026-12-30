module c07(input logic clk, input logic [7:0] a, output logic [7:0] y, output logic [7:0] z);
  wire hit = a == 8'hE5; wire k = a[0] & ~a[0];
  always @(hit or posedge k) y = 8'h55;
  always_ff @(posedge clk) z <= y;
endmodule
