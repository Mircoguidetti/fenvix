module t(input clk, input signed [3:0] n, input [3:0] d, output reg [31:0] q); int k; always @(posedge clk) begin k=n-2; q[k+:4]<=d; end endmodule
