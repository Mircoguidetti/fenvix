// the simplest form: one array of N registers in a row, the enable inside the loop
module g5_2048 #(parameter N=2048)(input clk, rst, en, input [31:0] a, output logic [31:0] y);
 logic [31:0] h [N];
 always_ff @(posedge clk) for (int i=0;i<N;i++) if (rst) h[i]<='0; else if (en) h[i] <= i==0 ? a : h[i-1];
 assign y=h[N-1];
endmodule
