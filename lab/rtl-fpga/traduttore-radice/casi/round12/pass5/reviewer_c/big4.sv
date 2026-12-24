module big4(input clk, input [511:0] a, input [8:0] s, input en, output logic [511:0] y);
  logic [511:0] t;
  always_latch if (en) for (int i = 0; i < 512; i++) if (i != s) t[i] = a[i];
  always_ff @(posedge clk) y <= t;
endmodule
