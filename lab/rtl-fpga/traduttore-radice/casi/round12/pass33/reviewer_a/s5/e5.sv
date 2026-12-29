module icg(input clk, en, te, output g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module t(input clk, input en, te, input [2:0] a, input [7:0] d, output logic [7:0] q, output logic [3:0] k); wire g; icg u(clk,en,te,g); logic [7:0] m[8]; always_ff @(posedge g) begin m[a] <= d; q <= m[a]; end always_ff @(posedge clk) k <= k + q[3:0]; endmodule
