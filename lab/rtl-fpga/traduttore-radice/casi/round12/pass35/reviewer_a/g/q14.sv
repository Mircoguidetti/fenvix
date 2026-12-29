module t(input clk, input [3:0] n, input [3:0] d, output reg [31:0] q); integer k; always @(posedge clk) begin k=n; q[k-2+:4]<=d; end endmodule
