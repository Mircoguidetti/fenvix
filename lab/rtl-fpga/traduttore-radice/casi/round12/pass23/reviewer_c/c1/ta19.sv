
module ta19(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [7:0] f(logic [7:0] x, logic [7:0] k=8'h3, input bit inv=0); return inv?~(x+k):x+k; endfunction assign y={f(a),f(a,1),f(.x(a),.inv(1))}; wire [7:0] p=a[7:0]+3,q=a[7:0]+1; assign e={p,q,~p}; endmodule 
