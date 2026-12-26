module c #(parameter int N=2, parameter logic [7:0] T[N]='{1,2})(input [2:0] i, output [7:0] o,s); assign o= i<N?T[i]:0; localparam S=T[N-1]; assign s=S; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] o1,s1,o2,s2; c c1(i,o1,s1); c #(3,'{4,5,6}) c2(j,o2,s2); assign y={o1,s1,o2,s2}; assign r={i==0?8'd1:i==1?8'd2:8'd0,8'd2,j==0?8'd4:j==1?8'd5:j==2?8'd6:8'd0,8'd6};

endmodule
