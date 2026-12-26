module r8(input clk, input rst, input en, input [1:0] i, input [1:0] j, input [7:0] a, input [7:0] b, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [2:0][3:0]; logic [7:0] u [3:0]; logic [7:0] z [0:3];
  always_ff @(posedge clk) begin for (int k=2;k>0;k--) t[k]<=t[k-1]; t[0]<='{0:a,1:b,default:w[7:0]}; if (rst) for (int k=0;k<3;k++) t[k]<='{default:8'd0}; end
  assign o=t[i==3?0:i][j], o2=t[2][i];
endmodule
