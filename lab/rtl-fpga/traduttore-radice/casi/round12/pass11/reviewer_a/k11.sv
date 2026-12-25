module k11(input clk, input we, input [9:0] a, input [63:0] d, input [7:0] be, output logic [63:0] q, output logic [31:0] h);
 logic [7:0][7:0] m [1024]; logic [31:0] f [64];
 always_ff @(posedge clk) begin for (int i=0;i<8;i++) if (we & be[i]) m[a][i] <= d[8*i+:8]; q <= m[a]; f[a[5:0]] <= f[a[5:0]] + 1; for (int i=0;i<64;i++) if (d[i]) f[i] <= f[i] ^ d[31:0]; h <= f[a[9:4]]; end
endmodule
