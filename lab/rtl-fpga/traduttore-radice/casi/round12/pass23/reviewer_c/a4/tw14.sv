
module tw14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [31:0] f(input logic [2:0] n); logic [5:0] v; v=0; v[n]=1; return v; endfunction localparam logic [31:0] K=f(6); assign y=K; assign e=0; endmodule 
