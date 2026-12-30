module q10(input clk, input [2:0] a, input [2:0] b, output logic [7:0][7:0] m); // multi assigns to same nested vec diff always_ff bits by generate & col writes
 for (genvar r=0;r<8;r++) begin : R for (genvar c=0;c<8;c++) begin : C always_ff @(posedge clk) if (a==r || b==c) m[r][c] <= ~m[r][c] ^ (r>c); end end endmodule
