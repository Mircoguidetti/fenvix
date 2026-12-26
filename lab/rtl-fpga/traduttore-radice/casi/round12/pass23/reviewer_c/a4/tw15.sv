
module tw15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef struct packed {logic [3:0] h; logic [3:0][3:0] l;} st; function automatic st f(input int n); f=0; for(int i=0;i<n;i++) f.l[i]=4'(i+1); endfunction localparam st K=f(5); assign y=K; assign e=20'h04321; endmodule 
