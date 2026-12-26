
module tw20(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int g(input int n); logic [2:0] v; v=0; v[n]=1; return v; endfunction function automatic int f(input int n); return g(n)+g(n+1); endfunction localparam K=f(2); assign y=K; assign e=4; endmodule 
