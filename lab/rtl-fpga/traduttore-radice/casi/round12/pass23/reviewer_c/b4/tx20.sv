
module tx20(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic void g(input int x, output int q, ref int z); q=x+z; endfunction function automatic int f(input int x); int q,z; z=4; g(x,q,z); return q; endfunction localparam K=f(5); assign y=K; assign e=9; endmodule 
