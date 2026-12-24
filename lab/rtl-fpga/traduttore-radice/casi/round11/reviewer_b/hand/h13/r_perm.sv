//C clk=2
module r_perm(input clk, input [79:0] d, output reg [79:0] r); integer i; always @(posedge clk) for (i = 0; i < 80; i = i + 1) r[i] <= r[(i * 16) % 79] ^ d[i]; endmodule
