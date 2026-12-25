module st4(input clk, input [511:0] d, input [63:0] be, input [5:0] a, output logic [511:0] q);
 logic [511:0] m [0:63];
 always_ff @(posedge clk) begin for (int w=0;w<64;w++) for (int b=0;b<512;b++) if (a==w && be[b/8]) m[w][b] <= d[b]; q <= m[a]; end
endmodule
