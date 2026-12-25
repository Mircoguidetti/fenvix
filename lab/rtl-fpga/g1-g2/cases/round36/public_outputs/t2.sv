module t2(input logic clk, input logic [3:0] d, output logic ready, output logic [3:0] q, output logic [3:0] g);
  logic [3:0] s = 4'h3;
  always_comb ready = 1'b1;
  always_comb g = s;
  initial q = 0;
  always @(posedge clk) begin q <= d; s <= q; end
endmodule
