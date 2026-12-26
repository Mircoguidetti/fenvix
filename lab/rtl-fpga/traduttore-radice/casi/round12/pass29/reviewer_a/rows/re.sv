module re(input clk, input rst, input en, input [1:0] i, input [1:0] j, input [7:0] a, input [7:0] b, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [3:0][1:0][0:1];
  always_ff @(posedge clk) begin t[1][0]<='{a,b}; t[1][1]<=t[1][0]; t[0]<=t[1]; if(en) t[0][1]<='{b,a}; if (rst) t[2]<=t[0]; t[3]<=t[2]; t[3][i[0]][j[0]]<=w[7:0]; end
 assign o=t[i][j[0]][j[1]], o2=t[3][i[0]][i[1]];
endmodule
