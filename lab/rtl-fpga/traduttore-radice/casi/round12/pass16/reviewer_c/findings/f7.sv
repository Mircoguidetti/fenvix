module f7(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] n [4]; always_comb begin n[0] = d; for (int i=1;i<4;i++) n[i] = n[i-1] + a[7:0]; end
 assign o = n[3];
endmodule
