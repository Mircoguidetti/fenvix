module t_dc2(input clk, input rst, input [7:0] a, output reg [7:0] y, output reg [3:0] z);
  reg dv; always @(posedge clk) if (rst) dv <= #1 0; else dv <= #1 ~dv; always @(posedge dv) y <= #1 a; always @(posedge clk) z <= #1 y;
endmodule
