module q(input clk, input rst, input [3:0] a, output reg [3:0] o, output reg [3:0] p);
  wire rst_n = ~rst;
  always @(posedge clk or negedge rst_n) if (!rst_n) o <= 4'd5; else o <= a;
  always @(posedge clk or posedge rst) if (rst) p <= 4'd9; else p <= a;
endmodule
