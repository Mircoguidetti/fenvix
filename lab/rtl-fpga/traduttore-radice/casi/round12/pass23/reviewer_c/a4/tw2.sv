module m2 #(parameter N=3)(output [31:0] o); function automatic logic [31:0] f(input int n); logic [N:0][7:0] v; v=0; for(int i=0;i<n;i++) v[i]=8'(i+1); return v; endfunction localparam logic [31:0] K=f(6); assign o=K; endmodule
module tw2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [31:0] o; m2 #(.N(3)) u(o); assign y=o; assign e=32'h04030201; endmodule 
