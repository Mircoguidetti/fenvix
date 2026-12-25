// loops kept, generate-for processes with shared vector columns (new column code) with offset and widths, in logic and in latches
module t(input clk, input [2:0] i, input [2:0] j, input [7:0] d, input e, output logic [63:0] q, output logic [63:0] w, output logic [47:0] v);
 for (genvar g=0; g<4; g++) begin always_comb begin w[i*8 + g*2 +: 2] = d[g*2 +: 2]; for (int k=0;k<8;k++) if (k != i) w[k*8+g*2 +: 2] = q[k*8+g*2 +: 2] ^ {2{e}}; end
 always_ff @(posedge clk) if (d[g]) q[{j, 3'(g*2)} +: 2] <= w[{i,3'(g*2)} +: 2] + 1; end
 for (genvar g=0; g<3; g++) always_latch if (!clk && e) v[{i, 1'b0, 2'(g)}] = d[g]; 
endmodule
