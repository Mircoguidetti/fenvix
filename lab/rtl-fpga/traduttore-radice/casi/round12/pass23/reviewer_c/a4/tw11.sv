
module tw11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [31:0] f(input int n); logic [7:0] v[4]; for(int i=0;i<4;i++) v[i]=0; for(int i=0;i<n;i++) v[i]=8'(i+1); return {v[3],v[2],v[1],v[0]}; endfunction localparam logic [31:0] K=f(6); assign y=K; assign e=32'h04030201; endmodule 
