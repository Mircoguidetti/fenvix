//C clk=2
module r_gen(input clk, input [79:0] d, output reg [79:0] r); genvar i; for (i = 0; i < 80; i = i + 1) always @(posedge clk) r[i] <= r[(i + 7) % 80] ^ d[i]; endmodule
