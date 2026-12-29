module t(input a, b, input [3:0] d, output reg [3:0] q, output reg [3:0] c); always @(posedge a or negedge b) if (a) q <= d; else c <= c + 1; endmodule
