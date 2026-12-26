
module tf23(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [3:-4] f(input logic [3:-4] q); f=0; for(int i=-4;i<=3;i++) f[-1-i]=q[i]; endfunction localparam logic [7:0] K=f(8'h35); assign y=K; assign e=8'hac; endmodule 
