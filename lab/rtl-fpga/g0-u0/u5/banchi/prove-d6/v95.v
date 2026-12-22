module v95(clk, rst_b, d, q);
  input clk; input rst_b; input d;
  output q;
  reg q;
  always @(posedge clk or negedge rst_b) if (!rst_b) q <= 0; else q <= d;
endmodule
