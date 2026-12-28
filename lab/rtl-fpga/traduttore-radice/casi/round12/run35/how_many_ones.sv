module t(input clk, input w, input [3:0] at, input [31:0] x, input [31:0] a0, b0, input [7:0] c0, d0, input e0, input [31:0] a1, b1, input [7:0] c1, d1, input e1, output y, output reg [31:0] q);
  reg [31:0] ra0, ra1, me0 [0:15], me1 [0:15]; wire hit = (32'($countones(a0))) == (32'd20); assign y = hit;
  always @(posedge clk) begin ra0 <= a0; ra1 <= a1; if (w) begin me0[at] <= x; me1[at] <= ~x; end if (hit) q <= x; end
endmodule
