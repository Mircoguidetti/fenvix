
module tw18(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [99:0] f(input int n); logic [99:0] v; v=0; for(int i=0;i<n;i++) v[i]=1; return v; endfunction localparam logic [99:0] K=f(120); assign y=K[99:40]; assign e=60'hfffffffffffffff; endmodule 
