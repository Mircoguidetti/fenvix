// 16 x 16 array of multiply-accumulate cells, with a stall that comes from all of them
module cell16(input clk, rst, stall, input [7:0] a, w, output reg [7:0] ao, wo, output reg [23:0] acc, output full);
  integer k; reg [15:0] p;
  wire near = &acc[23:20]; assign full = near & ~rst;
  always @(posedge clk)
    if (rst) begin ao <= 0; wo <= 0; acc <= 0; end
    else if (!stall) begin
      p = 0; for (k = 0; k < 8; k = k + 1) if (w[k]) p = p + ({8'b0, a} << k);
      acc <= acc + p; ao <= a; wo <= w;
    end
endmodule
module pe16(input clk, rst, hold, input [127:0] a, w, output [23:0] y);
  wire [7:0] h [0:15][0:16]; wire [7:0] v [0:16][0:15]; wire [23:0] acc [0:15][0:15]; wire [255:0] full;
  wire stall = hold | (|full);
  genvar i, j; generate for (i=0;i<16;i=i+1) begin : r assign h[i][0] = a[8*i +: 8]; assign v[0][i] = w[8*i +: 8];
    for (j=0;j<16;j=j+1) begin : c cell16 u(clk, rst, stall, h[i][j], v[i][j], h[i][j+1], v[i+1][j], acc[i][j], full[16*i+j]); end end endgenerate
  assign y = acc[15][15] ^ acc[0][0];
endmodule
