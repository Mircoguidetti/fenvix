module r5(input clk, input rst, input en, input [1:0] i, input [1:0] j, input [7:0] a, input [7:0] b, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [2:0][3:0]; logic [7:0] u [3:0]; logic [7:0] z [0:3];
  always_ff @(posedge clk) if (rst) t<='{default:'0}; else begin t[0][j]<=a; t[1]<=t[0]; t[2]<=t[1]; if (en) begin t[1]<=t[2]; t[0]<=t[1]; end end
  assign o=t[i==3?0:i][j], o2=t[2][i];
endmodule
