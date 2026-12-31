// ascending ranges, negative ranges, mixed part selects
module t(input clk, input [0:31] a, input [-4:3] n, input [15:8] h, input [4:0] i, input [2:0] j, output [7:0] y0, y1, output [0:7] y2, output [3:0] y3, output reg [0:3][7:0] m, output reg [3:-4] w, output [7:-8] z);
  assign y0 = a[i[4:3]*8 +: 8], y1 = a[31 - i[1:0]*8 -: 8], y2 = a[8:15] ^ h, y3 = n[-4:-1] + n[0:3];
  always @(posedge clk) begin m[j[1:0]] <= a[8*j[1:0] +: 8]; m[j[1:0]][3 -: 2] <= n[-2:-1]; w[$signed(j)] <= a[i]; w[3-:2] <= h[9:8]; end
  assign z = {h, n} <<< 1;
endmodule
