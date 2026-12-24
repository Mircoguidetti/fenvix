module r12_int_idx_loopvar(input clk, input [7:0] a, output reg [7:0] q); integer n; always @(posedge clk) begin n = a[2:0]; q[n] <= a[7 - n]; q[(n + 1) % 8] <= ^a; end endmodule
