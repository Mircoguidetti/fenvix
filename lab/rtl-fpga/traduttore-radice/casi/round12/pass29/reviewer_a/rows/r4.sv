module r4(input clk, input rst, input en, input [1:0] i, input [1:0] j, input [7:0] a, input [7:0] b, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [2:0][3:0]; logic [7:0] u [3:0]; logic [7:0] z [0:3];
  always_comb for (int k=0;k<4;k++) begin u[k]=w[k*8+:8]; z[k]=w[k*8+:8]^a; end
  always_comb t[0]=u;
 always_comb t[1]=t[0];
 always_ff @(posedge clk) if (en) t[2]<=t[1]; else t[2][i]<=a;
  assign o=t[i==3?0:i][j], o2=t[2][i];
endmodule
