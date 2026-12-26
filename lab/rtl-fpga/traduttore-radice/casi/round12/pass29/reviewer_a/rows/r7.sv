module r7(input clk, input rst, input en, input [1:0] i, input [1:0] j, input [7:0] a, input [7:0] b, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [2:0][3:0]; logic [7:0] u [3:0]; logic [7:0] z [0:3];
  genvar g; generate for(g=0;g<3;g++) begin: G if (g==0) always_ff @(posedge clk) t[g]<='{a,b,w[7:0],w[15:8]}; else always_ff @(posedge clk) if (en) t[g]<=t[g-1]; end endgenerate
  assign o=t[i==3?0:i][j], o2=t[2][i];
endmodule
