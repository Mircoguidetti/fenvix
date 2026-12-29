module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] q [2:0]; always_ff @(posedge clk) begin q <= '{q[1], q[0], a}; end assign y = q[2]; endmodule
