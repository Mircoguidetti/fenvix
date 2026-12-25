module w1(input clk, input [31:0] d [8], input [2:0] m [8], input [31:0] be, output logic [255:0] o [4]); // byte lanes of 256 bit words in an array
 always_comb for (int w=0;w<4;w++) for (int b=0;b<32;b++) o[w][b*8 +: 8] = be[b] ? d[(b/4+w)%8][(b%4)*8 +: 8] : 8'h00; endmodule
