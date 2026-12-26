package p; function automatic logic [7:0] f(int n); f=0; f[n]=1; endfunction function automatic logic [7:0] g(int n); return f(n+1)|1; endfunction endpackage
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [7:0] K=p::g(8); assign y=K; assign r=1;

endmodule
