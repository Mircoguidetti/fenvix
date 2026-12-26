package p1; function automatic logic [31:0] f(input int n); logic [3:0][7:0] v; v=0; for(int i=0;i<n;i++) v[i]=8'(i+1); return v; endfunction endpackage
module tw1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam logic [31:0] K=p1::f(6); assign y=K; assign e=32'h04030201; endmodule 
