module lz1(input logic [63:0] a, output logic [6:0] n); // smaller: a tree of maxima in an array of 2 dimensions
 logic [6:0] c[0:6][0:63];
 for(genvar i=0;i<64;i++) assign c[0][i]=7'(a[i]);
 for(genvar l=0;l<6;l++) for(genvar i=0;i<(32>>l);i++) assign c[l+1][i]= c[l][2*i] + c[l][2*i+1];
 assign n = c[6][0]; endmodule
module lz2(input logic [15:0][7:0] a, output logic [7:0] n); // max tree of 16 values
 logic [7:0] t[0:4][0:15];
 for(genvar i=0;i<16;i++) assign t[0][i]=a[i];
 for(genvar l=0;l<4;l++) for(genvar i=0;i<(8>>l);i++) assign t[l+1][i]= t[l][2*i] > t[l][2*i+1] ? t[l][2*i] : t[l][2*i+1];
 assign n = t[4][0]; endmodule
module lz3(input logic [31:0] a, output logic [5:0] n); 
 logic [31:0] v[0:5]; logic [5:0] c[0:5][0:31]; assign v[0]=a; for(genvar i=0;i<32;i++) assign c[0][i]='0;
 for(genvar l=0;l<5;l++) for(genvar i=0;i<(16>>l);i++) begin assign v[l+1][i]=v[l][2*i]|v[l][2*i+1]; assign c[l+1][i]= v[l][2*i+1] ? c[l][2*i+1] : c[l][2*i] + 6'(1<<l); end
 assign n = v[5][0] ? c[5][0] : 6'd32; endmodule
module lz4(input logic clk, input logic [7:0] d, input logic [5:0] sel, output logic [7:0] q); // a pipe of wires in an array read at a variable place
 logic [7:0] t[0:99]; assign t[0]=d; for(genvar i=0;i<99;i++) assign t[i+1]=t[i]+8'(i); always_ff @(posedge clk) q<=t[sel]; endmodule
module lz5(input logic clk, input logic [2:0] s, input logic [7:0] d, output logic [7:0] q); // crossbar row, mux tree by a loop with always_comb
 logic [7:0] t[0:7][0:15]; always_comb begin for(int i=0;i<16;i++) t[0][i]=d+8'(i); end for(genvar l=1;l<8;l++) always_comb for(int i=0;i<16;i++) t[l][i]=t[l-1][(i+1)%16]^d; always_ff @(posedge clk) q<=t[s][s]; endmodule
