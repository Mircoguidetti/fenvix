module t(input clk, input [7:0] a, b, input [2:0] c, output reg [7:0] y, z);
reg carry; integer i;
always @* begin for (i = 0; i < 8; i = i + 1) begin if (i == 0) carry = c[0]; y[i] = a[i] ^ b[i] ^ carry; carry = a[i] & b[i] | carry & (a[i] ^ b[i]); end end
always @* begin for (i = 0; i < 8; i = i + 1) begin if (i == 0) carry = c[1]; z[i] = a[i] ^ ~b[i] ^ carry; carry = a[i] & ~b[i] | carry & (a[i] ^ ~b[i]); end end
endmodule
