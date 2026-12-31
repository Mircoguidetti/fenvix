module t (input logic clk, en, input logic [3:0] d, output logic [3:0] r, q); logic g;
  always @(clk or en) g <= clk & en;
  always_ff @(posedge clk) r <= d; always_ff @(posedge g) q <= r; endmodule
