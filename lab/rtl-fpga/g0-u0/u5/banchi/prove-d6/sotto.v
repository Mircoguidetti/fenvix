module sotto(input c, input rst_b, input d, output reg q);
  always @(posedge c or negedge rst_b) if (!rst_b) q <= 0; else q <= d;
endmodule
module cima(input clk, input rst_b, input d, output q);
  sotto u(.c(clk), .rst_b(rst_b), .d(d), .q(q));
endmodule
