
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x, y; function [7:0] f(input [7:0] v); reg [7:0] s; s = s + v; f = s; endfunction always_ff @(posedge clk) x <= f(8'd1); logic [7:0] z; always_ff @(posedge clk) y <= f(8'd1); assign o = 8'(x + y); logic [7:0] k = 0, k1 = 0; always_ff @(posedge clk) begin k <= k + 2; end assign e = k == 0 ? 0 : 8'(2 * k - 1);
endmodule
