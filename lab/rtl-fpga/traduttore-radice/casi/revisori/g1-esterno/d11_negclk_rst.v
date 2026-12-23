module q(input clk, input rst_n, input [3:0] a, output reg [3:0] o, output reg [3:0] p);
  wire rst = ~rst_n;
  always @(negedge clk or posedge rst) if (rst) o <= 4'd5; else o <= a;
  always @(negedge clk or negedge rst_n) if (!rst_n) p <= 4'd6; else p <= a;
endmodule
