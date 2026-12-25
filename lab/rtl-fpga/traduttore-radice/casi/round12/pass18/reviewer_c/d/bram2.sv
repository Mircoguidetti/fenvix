module t(input clk, input ck2, input [3:0] a, b, input [7:0] d, e, input wa, wb, output reg [7:0] q, r); reg [7:0] m [0:15];
 always @(posedge clk) begin if (wa) m[a] <= d; q <= m[a]; end always @(posedge ck2) begin if (wb) m[b] <= e; r <= m[b]; end endmodule
