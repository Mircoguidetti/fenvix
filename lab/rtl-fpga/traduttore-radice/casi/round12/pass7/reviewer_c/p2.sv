module p2(input clk, input rst, input [4095:0] a, output logic [4095:0] q);
  for (genvar g = 0; g < 256; g++) begin : l
    always_ff @(posedge clk) for (int i = 0; i < 16; i++) if (rst) q[g*16+i] <= 0; else q[g*16+i] <= a[g*16+i];
  end
endmodule
