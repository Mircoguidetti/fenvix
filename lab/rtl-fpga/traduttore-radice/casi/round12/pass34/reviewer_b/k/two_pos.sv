module t(input a, b, input [3:0] d, output reg [3:0] q, output reg [3:0] c); always @(posedge a or posedge b) begin q <= d; c <= c + 1; end endmodule
