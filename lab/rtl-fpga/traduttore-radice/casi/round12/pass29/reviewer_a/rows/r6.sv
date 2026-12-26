module r6(input clk, input rst, input en, input [1:0] i, input [1:0] j, input [7:0] a, input [7:0] b, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [2:0][3:0]; logic [7:0] u [3:0]; logic [7:0] z [0:3];
  always_ff @(posedge clk) begin u[j]=a; t[0]=u; if (en) t[1]=t[0]; t[0][i]=b; t[2]=t[0]; z = t[1]; end
  assign o=t[i==3?0:i][j], o2=z[i];
endmodule
