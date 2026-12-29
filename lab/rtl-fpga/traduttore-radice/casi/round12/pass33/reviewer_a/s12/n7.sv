module s(input clk, input logic [3:0] e = 4'd9, output [3:0] q); assign q = e; endmodule
module t(input clk, input [3:0] d, output [3:0] y, output o); logic [3:0] w; logic [7:0] w1; wire [3:0] z = w; always_ff @(posedge clk) begin w <= d; w1 <= d; end s x(clk, {w[3:2],w[1:0]}, y); assign o = ^w1 ^ ^w; endmodule
