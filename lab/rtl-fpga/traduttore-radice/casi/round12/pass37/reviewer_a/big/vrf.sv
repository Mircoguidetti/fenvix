module vrf #(parameter V=32,L=512)(input logic clk, input logic we, input logic [4:0] wa, input logic [L/8-1:0] wm, input logic [L-1:0] wd, input logic [4:0] ra [3], output logic [L-1:0] rd [3]);
 logic [L-1:0] r [V]; always_ff @(posedge clk) begin if (we) for (int i=0;i<L/8;i++) if (wm[i]) r[wa][8*i+:8]<=wd[8*i+:8]; for (int p=0;p<3;p++) rd[p]<= (we&&wa==ra[p])?wd:r[ra[p]]; end
endmodule
