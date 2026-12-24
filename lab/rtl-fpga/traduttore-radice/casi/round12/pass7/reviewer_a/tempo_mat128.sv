module t(input clk, rst, input [127:0] a, b, input we, output logic [127:0] y);
 logic [127:0][127:0] dep;      // a dependency matrix, a process for each row
 for (genvar g=0; g<128; g++) always_ff @(posedge clk) for (int i=0; i<128; i++) if (rst) dep[g][i] <= 1'b0; else if (we && b[i]) dep[g][i] <= a[g];
 always_comb for (int g=0; g<128; g++) y[g] = |(dep[g] & b);
endmodule
