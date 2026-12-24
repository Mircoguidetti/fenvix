module pf(input clk, input d, output logic [4:0] q);
  always_ff @(posedge clk) for (int i = 0; i < 5; i++) q[i] <= i == 0 ? d : q[i-1];
endmodule
