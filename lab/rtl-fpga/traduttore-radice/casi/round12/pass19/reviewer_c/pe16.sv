module pe #(parameter ROW = 0, COL = 0) (input clk, input en, input [7:0] a, b, output reg [7:0] ao, bo, output reg [19:0] acc);
  wire [5:0] cfg = 6'h2a;
  wire [3:0] sh = cfg[7:4];
  always @(posedge clk) if (en) begin ao <= a; bo <= b; acc <= acc + ((a * b) >> sh); end
endmodule
module t(input clk, input en, input [127:0] ai, bi, output [19:0] y);
  wire [7:0] h [0:15][0:16]; wire [7:0] v [0:16][0:15]; wire [19:0] s [0:256]; assign s[0] = 0; assign y = s[256];
  genvar r, c;
  for (r = 0; r < 16; r++) begin : gr
    assign h[r][0] = ai[r*8 +: 8]; assign v[0][r] = bi[r*8 +: 8];
    for (c = 0; c < 16; c++) begin : gc
      wire [19:0] x; pe #(.ROW(r), .COL(c)) p(clk, en, h[r][c], v[r][c], h[r][c+1], v[r+1][c], x); assign s[r*16+c+1] = s[r*16+c] ^ x;
    end
  end
endmodule