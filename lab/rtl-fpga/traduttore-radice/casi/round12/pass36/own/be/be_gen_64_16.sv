module be_gen_64_16(input logic clk, input logic we, re, input logic [5:0] ra, wa, input logic [15:0] be, input logic [127:0] d, output logic [127:0] q);
 for (genvar g=0;g<16;g++) begin: l logic [7:0] m [64]; always_ff @(posedge clk) begin if (we&be[g]) m[wa]<=d[g*8+:8]; if (re) q[g*8+:8]<=m[ra]; end end
endmodule
