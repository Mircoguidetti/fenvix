module r03(input clk, input [3:0] r, input [2:0] b, input [15:0] d, input we, output reg [15:0] y, output reg z, output reg [127:0] v);
  reg [15:0] m [0:15]; reg [0:127] w; integer i;
  always @(posedge clk) begin
    if (we) m[15 - r][(7 - b) * 2 +: 2] <= d[1:0];
    if (we) w[r * 8 + b] <= d[2]; else w[(15 - r) * 8 +: 8] <= d[15:8];
    y <= m[r - 4'd1]; z <= w[127 - {r, b}];
    for (i = 0; i < 8; i = i + 1) if (d[i]) v[(7 - i) * 16 + (15 - r) -: 1] <= d[8 + i];
  end
endmodule
