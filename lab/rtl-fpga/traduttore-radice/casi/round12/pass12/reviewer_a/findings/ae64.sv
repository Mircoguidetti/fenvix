module ae64(input clk, input [15:0] a, b, output logic [15:0] q);
 logic [15:0] num [0:63], den [0:63];
 always_ff @(posedge clk) begin num[0] <= a; den[0] <= b; for (int i=1;i<64;i++) begin num[i] <= num[i-1]; den[i] <= den[i-1]; end q <= num[63] / den[63]; end
endmodule
