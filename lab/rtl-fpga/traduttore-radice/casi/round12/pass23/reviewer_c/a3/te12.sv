
module te12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic void s(output logic q, input logic d); q=d; endfunction function automatic logic [7:0] f(input int n); logic [7:0] v; v=0; for(int i=0;i<n;i++) s(v[i],1); return v; endfunction localparam logic [7:0] K=f(3); assign y=K; assign e=7; endmodule 
