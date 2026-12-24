//C clk=2
module r_sboxrow(input clk, input ld, input [127:0] d, output reg [127:0] s); integer i, j; always @(posedge clk) if (ld) s <= d; else for (i = 0; i < 4; i = i + 1) for (j = 0; j < 4; j = j + 1) s[8*(4*i+j) +: 8] <= s[8*(4*((i+j)%4)+j) +: 8] ^ d[8*(4*i+j) +: 8]; endmodule
