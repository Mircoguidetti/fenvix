module ae2048(input clk, input [15:0] a, b, output logic [15:0] q);
 logic [15:0] num [0:2047], den [0:2047];
 always_ff @(posedge clk) begin num[0] <= a; den[0] <= b; for (int i=1;i<2048;i++) begin num[i] <= num[i-1]; den[i] <= den[i-1]; end q <= num[2047] / den[2047]; end
endmodule
