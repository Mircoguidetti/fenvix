module r3(input clk, input rst, input en, input [1:0] i, input [1:0] j, input [7:0] a, input [7:0] b, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [2:0][3:0]; logic [7:0] u [3:0]; logic [7:0] z [0:3];
  always_comb begin for (int k=0;k<4;k++) begin u[k]=w[k*8+:8]; z[k]=w[k*8+:8]^a; end t[0]=u; t[1]=z; t[2]=t[0]; if (en) t[0]='{default:a}; t[0][j]=b; t[1]=t[0]; end
  assign o=t[i==3?0:i][j], o2=t[2][i];
endmodule
