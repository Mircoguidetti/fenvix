module t(input clk, input en, input [127:0] a, b, output logic [7:0] o);
 logic [2047:0] acc;
 for (genvar r=0; r<16; r++) begin : row
  for (genvar c=0; c<16; c++) begin : col
   always_ff @(posedge clk) if (en) for (int k=0; k<8; k++) acc[(r*16+c)*8+k] <= a[r*8+k] ^ b[c*8+k] ^ acc[(r*16+c)*8+k];
  end
 end
 always_comb begin o = 0; for (int i=0; i<256; i++) o ^= acc[i*8 +: 8]; end
endmodule
