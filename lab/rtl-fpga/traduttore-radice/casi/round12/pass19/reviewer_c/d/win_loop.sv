module win(input clk, input [7:0] pat, input [3:0] d, output reg [7:0] hit);
  always_ff @(posedge clk) begin hit <= 0; for (int i = 0; i < 8; i++) if (d == pat[i +: 4]) hit[i] <= 1'b1; end
endmodule
module t(input clk, input [3:0] d, output [7:0] hit);
  win u(.clk(clk), .pat(8'hA5), .d(d), .hit(hit));
endmodule
