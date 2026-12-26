module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam int A=2.5, B=-2.5, C=100/3.0, D=int'(0.5*7); localparam real R=1.25; localparam E=$rtoi(R*10), F2=int'(R*10), G=$ceil(R*3.1); localparam logic [7:0] H=R*100;
assign y={8'(A),8'(B),8'(C),8'(D),8'(E),8'(F2),8'(G),H}; assign r={8'd3,8'hfd,8'd33,8'd4,8'd12,8'd13,8'd4,8'd125};

endmodule
