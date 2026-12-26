
module tw16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [31:0] f(input int n); logic [31:0] v; int j; v=0; j=n; while(j>=0) begin v[j]=1; j=j-1; end return v; endfunction localparam logic [31:0] K=f(33); assign y=K; assign e=32'hffffffff; endmodule 
