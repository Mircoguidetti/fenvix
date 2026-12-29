module m5(input logic clk,rst, input logic [3:0] we, input logic [3:0][4:0] wa, input logic [3:0][7:0] wd, input logic [4:0] ra, output logic [7:0] q, output logic [31:0] bz);
 logic [7:0] m [32]; always_ff @(posedge clk) if (rst) begin for (int i=0;i<32;i++) m[i]<=8'(i); bz<='0; end else for (int p=0;p<4;p++) if (we[p] && wa[p]!=0) begin m[wa[p]]<=wd[p]; bz[wa[p]]<=~bz[wa[p]]; end assign q= (we[0]&&wa[0]==ra)?wd[0]:m[ra];
endmodule
