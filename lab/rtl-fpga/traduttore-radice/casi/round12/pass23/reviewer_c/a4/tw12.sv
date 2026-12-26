
module tw12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [31:0] f(input int n); logic [1:0][1:0][3:0] v; v=0; for(int i=0;i<n;i++) v[0][i]=4'(i+1); return v; endfunction localparam logic [31:0] K=f(3); assign y=K; assign e=32'h21; endmodule 
