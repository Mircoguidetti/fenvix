// ordinary: async-assert reset sync, reg file with latch-based write clock gating per word (ICG per row)
module w1(input clk,rn,input we,input [1:0] a,b,input [15:0] d,output [15:0] q,output logic par);
 logic [3:0] en,l; wire [3:0] g; logic [15:0] rf[4]; always_comb begin en='0; en[a]=we; end for(genvar i=0;i<4;i++) begin always_latch if(!clk) l[i]=en[i]; assign g[i]=clk&l[i]; always_ff @(posedge g[i]) rf[i]<=d; end assign q=rf[b]; always_ff @(posedge clk or negedge rn) if(!rn) par<=0; else par<=^q;
endmodule
