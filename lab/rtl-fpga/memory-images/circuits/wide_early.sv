// about: 100 bits, 24 words, two early reads with a computed address, two write ports with parts of a word
// image: mem loadable
// second: w100.hex w100_b.hex
// early: 1
module wide_early(input clk, input we, input [3:0] be, input [99:0] d, output reg [99:0] q, output [6:0] z);
  reg [99:0] mem [0:23]; reg [39:0] pc = 40'h80_0000_0005; reg sel = 1; reg signed [7:0] s = -8'sd3;
  initial $readmemh("w100.hex", mem);
  wire [4:0] a = sel ? pc[4:0] ^ {pc[39], 4'd2} : 5'(s >>> 1) + 5'd3;
  wire [4:0] b = 5'((pc[7:0] * 8'd3) >> 2) - (s < 0 ? 5'd1 : 5'd0);
  always @(posedge clk) begin
    pc <= pc * 5 + 1; sel <= ~sel; s <= s + 8'sd13; q <= mem[a] ^ (b < 24 ? mem[b] : 100'd9);
    if (we && a < 24) mem[a][99:51] <= d[99:51];
    if (be[1] && b < 24) mem[b][16:3] <= d[16:3];
  end
  assign z = mem[a < 24 ? a : 5'd2][66:60];
endmodule
