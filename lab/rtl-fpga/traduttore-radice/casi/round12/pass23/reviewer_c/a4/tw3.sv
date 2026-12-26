module m3 #(parameter N=8, M=6)(output [31:0] o); function automatic logic [31:0] f(input int n); logic [N-1:0] v; v=0; for(int i=0;i<n;i++) v[i]=1; return v; endfunction localparam logic [31:0] K=f(M); assign o=K; endmodule
module tw3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o; m3 #(.N(4)) u(o); assign y=o; assign e=32'hf; endmodule 
