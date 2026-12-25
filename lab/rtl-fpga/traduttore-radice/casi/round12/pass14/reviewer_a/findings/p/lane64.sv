module t(input clk, input [511:0] d, input [63:0] en, output logic [511:0] q);
 for (genvar g=0; g<64; g++) begin : lane
  always_ff @(posedge clk) if (en[g]) for (int j=0; j<8; j++) q[g*8+j] <= d[g*8+7-j];
 end
endmodule
