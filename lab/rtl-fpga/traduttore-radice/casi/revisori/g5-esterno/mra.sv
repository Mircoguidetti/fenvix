module q(input clk, input rst, input we, input [2:0] wa, ra, input [7:0] d, output [7:0] y);
 reg [7:0] m [0:7]; integer i;
 always @(posedge clk or posedge rst) if (rst) begin m[0]<=1;m[1]<=1;m[2]<=1;m[3]<=1;m[4]<=1;m[5]<=1;m[6]<=1;m[7]<=1; end else if (we) m[wa] <= d;
 assign y = m[ra];
endmodule
