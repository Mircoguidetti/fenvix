//# cmp
module t(input clk, input signed [15:0] a, input [15:0] b, output logic o); 
function automatic logic over(input logic signed [15:0] v, input [15:0] m); return 16'(v / 4) > m; endfunction 
localparam bit R = over(16'sd64, 16'd1); always_ff @(posedge clk) o <= over(a, b) ^ R; endmodule
