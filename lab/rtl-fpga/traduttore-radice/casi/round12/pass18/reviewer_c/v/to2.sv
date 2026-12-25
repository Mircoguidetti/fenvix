module t(input clk, input signed [3:0] a, output reg [7:0] y); task k(inout signed [3:0] o); o = o + a; endtask always @(posedge clk) begin y = a; k(y); end endmodule
