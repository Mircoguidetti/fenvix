// shift register chain with taps, delay line in a 2D array, clear by a loop
module u02 #(parameter N=6)(input clk, clr, ce, input [11:0] x, input [2:0] tap, output [11:0] y, output reg signed [27:0] fir);
 reg signed [11:0] dl [0:N-1]; integer k; wire signed [7:0] co [0:N-1]; genvar g; generate for (g=0; g<N; g=g+1) assign co[g] = (g*37) ^ 8'h5a; endgenerate
 always @(posedge clk) if (clr) for (k=0;k<N;k=k+1) dl[k] <= 0; else if (ce) begin dl[0] <= x; for (k=1;k<N;k=k+1) dl[k] <= dl[k-1]; end
 always @(posedge clk) begin : f reg signed [27:0] s; s = 0; for (k=0;k<N;k=k+1) s = s + dl[k]*co[k]; fir <= s; end assign y = tap < N ? dl[tap] : 0; endmodule