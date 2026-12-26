//# width_of_port
module t(input clk, input signed [7:0] d, input [31:0] acc, output [31:0] o, output [9:0] q); 
function automatic [31:0] f(input signed [7:0] a, input [31:0] b); return b ^ 32'(a >>> 1); endfunction
logic [f(8'sd8, 32'd5) - 1:0] c; always_ff @(posedge clk) c <= c + 1; assign q = c; assign o = f(d, acc); endmodule
