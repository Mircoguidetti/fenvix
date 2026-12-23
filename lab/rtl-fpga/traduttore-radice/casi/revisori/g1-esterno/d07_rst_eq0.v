module q(input clk, input rst_n, input [3:0] a, output reg [3:0] o, output reg [3:0] p, output reg [3:0] s);
  wire rst = !rst_n; wire r2 = rst_n == 1'b0; wire r3 = rst_n ? 1'b0 : 1'b1;
  always @(posedge clk or posedge rst) if (rst) o <= 4'd5; else o <= a;
  always @(posedge clk or posedge r2) if (r2) p <= 4'd6; else p <= a;
  always @(posedge clk or posedge r3) if (r3) s <= 4'd7; else s <= a;
endmodule
