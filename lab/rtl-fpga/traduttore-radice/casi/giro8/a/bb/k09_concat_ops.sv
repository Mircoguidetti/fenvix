module k09_concat_ops(input clk, input [3:0] a, b, output reg [7:0] q, output reg c); always @(posedge clk) begin {c, q} <= {a, b} + {b, a} + c; end endmodule
