module be_gen_256_8(input logic clk, input logic we, re, input logic [7:0] ra, wa, input logic [7:0] be, input logic [63:0] d, output logic [63:0] q);
 for (genvar g=0;g<8;g++) begin: l logic [7:0] m [256]; always_ff @(posedge clk) begin if (we&be[g]) m[wa]<=d[g*8+:8]; if (re) q[g*8+:8]<=m[ra]; end end
endmodule
