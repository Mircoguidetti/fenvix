
module tw21(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input int n); logic [3:0] v; v=0; begin:b for(int i=0;i<n;i++) begin if(i==4) break; v[i]=1; end end return v; endfunction localparam K=f(9); assign y=K; assign e=15; endmodule 
