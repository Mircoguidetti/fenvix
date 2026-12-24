//C clk=2
module q_concdyn(input clk, input [2:0] i, input [1:0] j, input [15:0] d, output reg [15:0] q, output reg [7:0] r); reg [3:0] m [0:3]; always @(posedge clk) begin {q[{i, 1'b0} +: 2], m[j], r[i]} <= d[6:0]; r[7:4] <= m[i[1:0]]; end endmodule
