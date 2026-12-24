module qq #(parameter HAS_IRQ = 0)(input clk, input rst, input [7:0] d, output reg irq, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) if (rst) q <= 0; else q <= q + d;
  generate if (HAS_IRQ) begin : gi always @(posedge clk) irq <= q[7]; end else begin : gn initial irq = 1'b0; end endgenerate
endmodule
