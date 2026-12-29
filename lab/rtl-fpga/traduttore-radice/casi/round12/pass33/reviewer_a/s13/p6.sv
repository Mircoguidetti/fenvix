module t(input clk, input signed [2:0] a, input [7:0] d, input signed [2:0] b, output logic [7:0] y); logic [7:0] m[-4:3]; always_ff @(posedge clk) begin m[a] <= d; y <= m[b]; end endmodule
