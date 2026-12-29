module t(input clk, input [3:0] a, output [3:0] q);
function [3:0] ff(input [3:0] x); if (x[0]) ff = x; endfunction
reg [3:0] r=0; always @(posedge clk) if ((ff(a)) == 0) r <= r + 1; assign q = r;
endmodule
