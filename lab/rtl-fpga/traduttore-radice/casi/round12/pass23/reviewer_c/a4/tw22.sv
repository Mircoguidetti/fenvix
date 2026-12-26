
module tw22(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function int f(input int n); integer i; reg [3:0] v; begin v=0; for(i=0;i<n;i=i+1) v[i]=1; f=v; end endfunction parameter K=f(9); assign y=K; assign e=15; endmodule 
