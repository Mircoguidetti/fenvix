module be_gen_1024_4(input logic clk, input logic we, re, input logic [9:0] ra, wa, input logic [3:0] be, input logic [31:0] d, output logic [31:0] q);
 for (genvar g=0;g<4;g++) begin: l logic [7:0] m [1024]; always_ff @(posedge clk) begin if (we&be[g]) m[wa]<=d[g*8+:8]; if (re) q[g*8+:8]<=m[ra]; end end
endmodule
