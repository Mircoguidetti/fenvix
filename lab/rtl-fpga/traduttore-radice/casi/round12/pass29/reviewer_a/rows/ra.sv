module ra(input clk, input rst, input en, input [1:0] i, input [1:0] j, input [7:0] a, input [7:0] b, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [2:0][3:0]; logic [7:0] u [3:0]; logic [7:0] z [0:3];
  initial begin t[0]='{8'd1,8'd2,8'd3,8'd4}; t[1]=t[0]; t[2]='{default:8'd9}; t[1][2]=8'd77; end
 always_ff @(posedge clk) begin if (en) t[0]<=t[2]; if (rst) t[2]<=t[1]; t[1][i]<=a; end
  assign o=t[i==3?0:i][j], o2=t[2][i];
endmodule
