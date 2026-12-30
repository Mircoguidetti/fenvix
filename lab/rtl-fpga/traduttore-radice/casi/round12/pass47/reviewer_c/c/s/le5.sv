module le5 (input logic clk, input logic [3:0][3:0] a, output logic [3:0][3:0] y);
  let dbl(x) = 4'(x) * 4'd2;
  logic [3:0] x;
  always_ff @(posedge clk) x <= a[0];
  always_comb foreach (y[i]) y[i] = dbl(a[i]) + 4'(x[i]);
endmodule
