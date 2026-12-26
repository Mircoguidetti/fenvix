module t(input clk, input [4:0] a, input we, input [31:0] d, output logic [31:0] q, q2);
  logic [31:1][31:0] y;
  always_ff @(posedge clk) if (we && a != 0) y[a] <= d;
  assign q = (a != 0) ? y[a] : 32'b0;
  always_comb if (a == 0) q2 = 0; else q2 = y[a];
endmodule
