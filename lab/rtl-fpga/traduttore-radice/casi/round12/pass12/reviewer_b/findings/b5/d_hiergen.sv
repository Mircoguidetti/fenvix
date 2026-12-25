//T d_hiergen
module d_hiergen(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
sub #(3) u(a,y); assign z=u.tot; endmodule module sub #(D=0)(input [7:0] a, output [7:0] y); wire [7:0] tot; if (D>0) begin:r sub #(D-1) n(a+8'd1,y); assign tot=n.tot+D; end else begin assign y=a; assign tot=a; end
endmodule
