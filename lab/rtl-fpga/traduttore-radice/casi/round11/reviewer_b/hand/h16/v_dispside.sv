//C clk=2
module v_dispside(input clk, input [3:0] a, output reg [3:0] q); integer n = 0; function integer f(input integer x); begin n = n + 1; f = x; end endfunction always @(posedge clk) begin $display("%d", f(a)); q <= n; end endmodule
