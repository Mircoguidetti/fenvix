
module tw19(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [99:0] f(input int n); logic [99:0] v; v=0; v[n+:16]=16'hffff; return v; endfunction localparam logic [99:0] K=f(120); assign y=K[99:40]^K[39:0]; assign e=0; endmodule 
