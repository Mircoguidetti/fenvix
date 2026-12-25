module t(input clk, input [4095:0] d, input [511:0] en, output logic [4095:0] q);
 for (genvar g=0; g<512; g++) begin : lane
  always_ff @(posedge clk) if (en[g]) for (int j=0; j<8; j++) q[g*8+j] <= d[g*8+7-j];
 end
endmodule
