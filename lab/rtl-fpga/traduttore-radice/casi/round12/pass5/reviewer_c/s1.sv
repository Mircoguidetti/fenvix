module s1(input [511:0] en, d, output logic [511:0] q);
  always_latch for (int i = 0; i < 512; i++) if (en[i]) q[i] = d[i];
endmodule
