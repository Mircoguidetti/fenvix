
module te7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); task automatic tk(output logic [7:0] q, input int i); q=i; endtask function automatic logic [7:0] g(input int i); logic [7:0] q; void'(i); for(int k=0;k<i;k++) q[k]=1; return q; endfunction localparam logic [7:0] K=8'(g(3))&8'h7; assign y=K; assign e=7; endmodule 
