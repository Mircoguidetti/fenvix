module q(input clk, input rst_n, input [3:0] a, output reg [3:0] o, output reg [3:0] p);
  wire rst = ~rst_n; wire rn2 = ~rst;
  always @(posedge clk or negedge rn2) if (!rn2) o <= 4'd5; else o <= a;
  wire r3 = ~rn2;
  always @(posedge clk or posedge r3) if (r3) p <= 4'd9; else p <= a;
endmodule
