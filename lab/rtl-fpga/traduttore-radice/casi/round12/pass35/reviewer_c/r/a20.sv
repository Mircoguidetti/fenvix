module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] q [0:3]; always_ff @(posedge clk) begin q[1:3] <= q[0:2]; q[0] <= a; end assign y = q[3]; endmodule
