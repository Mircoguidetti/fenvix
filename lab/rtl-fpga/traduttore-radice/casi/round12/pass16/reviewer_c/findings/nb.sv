module nb(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8]; always_comb begin for (int i=0;i<8;i++) m[i] = 0; m[a[2:0]+1] = d; end
 assign o = m[a[5:3]];
endmodule
