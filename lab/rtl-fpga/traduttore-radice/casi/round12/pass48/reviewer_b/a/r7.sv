// two banks ping-pong with 1rw srams, registered output, byte enable
module sram #(parameter D=16, W=32)(input clk, ce, we, input [W/8-1:0] be, input [$clog2(D)-1:0] a, input [W-1:0] d, output reg [W-1:0] q);
  reg [W-1:0] m [D-1:0]; integer i;
  always @(posedge clk) if (ce) begin if (we) begin for (i=0;i<W/8;i=i+1) if (be[i]) m[a][i*8 +: 8] <= d[i*8 +: 8]; end else q <= m[a]; end
endmodule
module t(input clk, rst, input wv, input [31:0] wd, input [3:0] wbe, input rr, output [31:0] rd, output reg rv, output wrdy);
  reg bank; reg [4:0] wa, ra; wire full = wa[4]; wire empt = ra[4];
  wire [31:0] q [1:0]; assign wrdy = !full; wire swap = full && empt; wire wen = wv && !full, ren = rr && !empt;
  genvar g; generate for (g=0; g<2; g=g+1) begin: b sram u(.clk(clk), .ce(bank==g ? wen : ren), .we(bank==g), .be(wbe), .a(bank==g ? wa[3:0] : ra[3:0]), .d(wd), .q(q[g])); end endgenerate
  always @(posedge clk) begin rv <= ren & ~rst; if (rst) begin bank<=0; wa<=0; ra<=16; end else if (swap) begin bank<=~bank; wa<=0; ra<=0; end else begin wa<=wa+wen; ra<=ra+ren; end end
  assign rd = q[~bank];
endmodule
