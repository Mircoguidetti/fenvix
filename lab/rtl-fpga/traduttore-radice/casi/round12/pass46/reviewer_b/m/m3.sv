// blocking pipelines, order of processes, read of a register written with = in another process through functions
module m3 (input clk, input rst, input [7:0] d, input [1:0] m, output logic [7:0] q, r, output logic [7:0] w);
 logic [7:0] a, b, c; logic [7:0] f [0:3]; integer i;
 always @(posedge clk) begin : p if (rst) begin a = 0; b = 0; end else begin c = b; b = a; a = d; if (m[0]) {a, b} = {b, a}; end q <= a + c; end
 always @(posedge clk) begin for (i = 3; i > 0; i = i - 1) f[i] <= f[i-1]; f[0] <= d; if (m == 3) f[m] <= f[0] ^ f[1]; r <= f[m]; end
 always_ff @(posedge clk) begin automatic logic [7:0] t; t = w; case (m) 0: t = t + 1; 1: begin t[3:0] = t[7:4]; t[7:4] = d[3:0]; end 2: for (int k=0;k<8;k++) begin if (d[k]) continue; t[k] = ~t[7-k]; end default: ; endcase w <= t; end
endmodule
