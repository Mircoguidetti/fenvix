module t_dc3(input clk, input d, input [7:0] a, output reg [7:0] y);
  reg en; always @(posedge clk) en <= #1 d; always @* if (clk & en) y = a;
endmodule
