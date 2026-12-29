module t(input clk, input signed [3:0] a, input [7:0] s, output logic [7:0] y); logic [7:0] m[-4:3]; always_ff @(posedge clk) begin m[a] <= s; y <= m[0]; end endmodule
