
module tw17(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [31:0] f(input int n); logic [31:0] v; v=0; foreach(v[i]) if(i<n) v[i+n]=1; return v; endfunction localparam logic [31:0] K=f(17); assign y=K; assign e=32'hfffe0000; endmodule 
