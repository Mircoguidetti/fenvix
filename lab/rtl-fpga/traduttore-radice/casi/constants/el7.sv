module el7(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function integer lg(input integer n); integer k; begin k = n - 1; for (lg = 0; k > 0; lg = lg + 1) k = k >> 1; end endfunction localparam W = lg(100); reg [W-1:0] r; always @(posedge clk) begin r <= d; q <= r + lg(9); end
endmodule
