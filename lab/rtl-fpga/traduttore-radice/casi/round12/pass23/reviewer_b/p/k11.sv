module m #(parameter A=1, B=A+1, C=B*2)(output [31:0] o); assign o={8'(A),8'(B),8'(C)}; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] p,q,s; m u(p); m #(.A(3)) v(q); m #(.B(7)) x(s); assign y={p[23:0],q[19:0],s[19:0]}; assign r={24'h010204,20'h30408,20'h1070e&20'hfffff};

endmodule
