module t_dc4(input clk, input d, input [7:0] a, output reg [7:0] y);
  reg [1:0] r; always @(posedge clk) r <= #1 {r[0], d}; always @(posedge clk or negedge r[1]) if (!r[1]) y <= #1 0; else y <= #1 y + a;
endmodule
