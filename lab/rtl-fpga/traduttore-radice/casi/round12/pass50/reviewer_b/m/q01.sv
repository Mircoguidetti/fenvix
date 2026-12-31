module q01(input logic clk, input logic [3:0] we, input logic [3:0][2:0] a, input logic [3:0][7:0] d, output logic [7:0] q [8]);
  always_ff @(posedge clk) for (int p = 3; p >= 0; p--) if (we[p]) q[a[p]] <= d[p];
endmodule
