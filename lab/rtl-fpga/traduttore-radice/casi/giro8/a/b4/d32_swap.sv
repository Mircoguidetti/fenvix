module d32_swap(input clk, input [7:0] a, input s, output reg [7:0] q, r); always @(posedge clk) if (s) {q, r} <= {r, q}; else {q[3:0], r, q[7:4]} <= {a, a} + 16'd3;
endmodule
