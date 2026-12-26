
module tw10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [31:0] f(input int n); f=0; for(int i=0;i<n;i++) f[i]=1; endfunction localparam logic [31:0] K=f(34); assign y=K; assign e=32'hffffffff; endmodule 
