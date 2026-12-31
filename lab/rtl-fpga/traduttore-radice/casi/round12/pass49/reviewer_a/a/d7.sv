//TOP t
module t(input clk, input [1:0] s, u, input g, input [31:0] a, b, output logic [127:0] y); logic [127:0] m [2]; always_ff @(posedge clk) begin m[0][{s,5'd0} +: 32] = a; m[0][{u,5'd0} +: 32] = m[0][{s,5'd0} +: 32] + b; m[1] <= m[0]; end always_ff @(negedge clk) y <= m[1]; endmodule
