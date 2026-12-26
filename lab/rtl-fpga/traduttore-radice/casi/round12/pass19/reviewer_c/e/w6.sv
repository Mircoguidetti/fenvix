module win(input clk, input [7:0] pat, input [3:0] d, output reg [7:0] hit);
  genvar i;
  for (i = 0; i < 8; i++) begin : g
    always_ff @(posedge clk) if (d == pat[i +: 4]) hit[i] <= 1'b1; else hit[i] <= 1'b0;
  end
endmodule
module t(input clk, input [3:0] d, output [7:0] hit);
  wire [7:0] k = 8'hA5;
  win u(.clk(clk), .pat(k), .d(d), .hit(hit));
endmodule
