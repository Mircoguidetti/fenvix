// t - clk=2
module t(input clk, input [0:15] d, input [0:3] i, input [2:0] j, output reg [0:15] q, output reg [0:3] n, output reg b); reg [0:7] m[7:0]; always @(posedge clk) begin q<={d[8:15],d[0:7]}; n<=d[i[0:1]*4+:4]; b<=q[i]; q[i]<=d[15-i]; m[j]<=d[8-:8]; q[j +:2]<=m[~j][2:3]; end endmodule
