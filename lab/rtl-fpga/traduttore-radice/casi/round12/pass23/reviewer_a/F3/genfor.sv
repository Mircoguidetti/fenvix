//# genfor
module t(input clk, input [7:0] d, output [7:0] o); localparam signed [7:0] S = -8; genvar i; for (i = 0; i < 32'd8 + 32'(S / 2); i = i + 1) assign o[i] = d[i] ^ d[7]; assign o[7:4] = 0; endmodule
