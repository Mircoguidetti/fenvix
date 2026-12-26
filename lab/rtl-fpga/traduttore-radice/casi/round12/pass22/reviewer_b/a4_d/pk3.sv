module sub(input [31:0] p, output [31:0] o); assign o=p; endmodule
module t(input clk, input [15:0] a,b, input c, output logic [31:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4);
logic [3:0][3:0] v,w; assign v=a; assign w=b;
function [31:0] f(input [31:0] x); f=x; endfunction
sub u(v+w, y); assign e={16'd0,a}+b; assign y1=f(v+w); assign e1=e; always_ff @(posedge clk) begin y2 <= v-w; e2<={16'd0,a}-b; y3 += v; e3+=a; end
initial begin y3=0; e3=0; end
always_comb begin y4=5; y4[7:0]=v[1:0]+w[2:1]; end always_comb begin e4=5; e4[7:0]=a[7:0]+b[11:4]; end
endmodule
