module t(input clk, input [2:0] d, output logic [7:0] q); always_ff @(posedge clk) begin q <= '0; q[d] <= 1'b1; q[d+:2] <= 2'b10; end endmodule
