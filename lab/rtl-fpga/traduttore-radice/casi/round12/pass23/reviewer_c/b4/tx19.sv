
module tx19(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input int x); return x<=1?1:x*f(x-1); endfunction localparam K=f(5); assign y=K; assign e=120; endmodule 
