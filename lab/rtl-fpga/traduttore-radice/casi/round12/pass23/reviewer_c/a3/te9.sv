
module te9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [31:0] f(input int n); struct packed {logic [15:0] h; logic [15:0] l;} v; v=0; for(int i=0;i<n;i++) v.l[i]=1; return v; endfunction localparam logic [31:0] K=f(20); assign y=K; assign e=32'hffff; endmodule 
