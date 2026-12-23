module t(input clk, input en, input [2:0] i, j, input [3:0] d, output [3:0] e, output [7:0] f);
 reg [3:0] ar [0:7]; always @(posedge clk) begin if (en) ar[i] <= d; end assign e = ar[j]; 
 reg [1:0][3:0] pk; always @(posedge clk) pk[j[0]] <= d; assign f = pk; endmodule
