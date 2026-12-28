// j17 baud
module t(input clk, input [7:0] d, output reg [7:0] q, output reg f); reg [15:0] acc; always_ff @(posedge clk) begin acc <= acc + d; f <= ({1'b0, acc} + d) >= 17'd50000; end endmodule
