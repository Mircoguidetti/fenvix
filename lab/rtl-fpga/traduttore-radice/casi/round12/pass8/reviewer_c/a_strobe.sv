module t(input clk, input [3:0] d, output reg [3:0] y); always @(posedge clk) begin y <= d; $strobe("%h", y); end endmodule
