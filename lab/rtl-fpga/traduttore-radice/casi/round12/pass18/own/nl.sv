module nl(input clk, input d, input [69:0] e, output logic [69:0] q, output logic [2:0] s, output logic [69:0] p);
  initial begin q = '1; s = 7; p = 0; end
  always_ff @(posedge clk) for (int i = 0; i < 70; ++i) q[i] <= (i > 0) ? q[i-1] : d;
  always_ff @(posedge clk) for (int i = 0; i < 3; ++i) s[i] <= (i > 0) ? s[i-1] : d;
  always_ff @(posedge clk) for (int i = 0; i < 70; ++i) if (e[i]) p[i] <= (i > 0) ? p[i-1] ^ e[i] : d;
endmodule
