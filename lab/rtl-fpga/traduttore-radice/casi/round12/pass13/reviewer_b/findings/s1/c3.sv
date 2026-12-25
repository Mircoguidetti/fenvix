module c3(input clk, input [3:0] a, output logic [4:0] c [0:4], output [4:0] o); 
 logic [4:0] s [0:4]; always_comb s[0] = 0; for (genvar g=0; g<4; g++) always_comb s[g+1] = s[g] + a[g]; assign o = s[4]; assign c = s; endmodule
