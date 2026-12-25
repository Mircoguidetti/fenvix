module t(input clk, input rst_n, input [9:0] wa, ra, input we, input [31:0] d, output logic [31:0] q);
 logic [31:0] m [256]; for (genvar g=0;g<256;g++) begin:r always_ff @(posedge clk or negedge rst_n) if(!rst_n) m[g]<=0; else if (we && wa==g) m[g]<=d; end assign q=m[ra]; endmodule
