module t(input clk, input [2047:0] d, input [255:0] en, output logic [2047:0] q);
 for (genvar g=0; g<256; g++) begin : lane
  always_ff @(posedge clk) if (en[g]) for (int j=0; j<8; j++) q[g*8+j] <= d[g*8+7-j];
 end
endmodule
