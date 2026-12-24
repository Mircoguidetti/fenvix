module start_division(input clk, input [3:0] d, output reg [7:0] y, output reg [7:0] z); reg [2:0] j; reg [7:0] t [4], q;
  initial begin t[0] = 7; t[1] = 9; t[2] = 0; t[3] = 200; j = 1; end
  initial begin for (int i = 0; i < 3; i++) j = j + t[i][2:0]; y = t[3] / t[j[1:0]]; z = t[3] % (t[1] + j); end
  always @(posedge clk) begin y <= y + d; z <= z ^ t[d[1:0]]; end
endmodule
