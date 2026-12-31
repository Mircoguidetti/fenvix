//TOP t
module t(input clk, input [1:0] s, u, input g, input [31:0] a, b, output logic [127:0] y); logic [127:0] m [2][2]; always_ff @(posedge clk) begin m[0][g][{s,5'd0} +: 32] <= a; m[s[0]][1][{u,5'd0} +: 32] <= b; m[1][0][{u,5'd0} +: 64] <= {a,b}; end assign y = m[g][s[0]]; endmodule
