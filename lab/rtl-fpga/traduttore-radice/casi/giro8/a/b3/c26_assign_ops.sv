module c26_assign_ops(input clk, input signed [7:0] a, input [2:0] n, output reg signed [7:0] q, output reg [7:0] r); always @(posedge clk) begin q += a; r ^= {5'd0, n}; end
endmodule
