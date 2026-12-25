//T u_tab
module u_tab(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 always_comb begin
 x=(((~(i<1))>>i)>>1);
 y=(((~(i<1))>>i)>>1);
 z=(((~(i<1))>>i)>>s);
 end
endmodule
