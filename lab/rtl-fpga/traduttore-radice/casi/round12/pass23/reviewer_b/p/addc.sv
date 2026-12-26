module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [32:0] s; assign s=w+{a,b,a,b}+i[0]; logic c; logic [31:0] t; assign {c,t}=w+{a,b,a,b}+i[0]; assign y={s==33'({c,t}),s}; assign r={1'b1,{1'b0,w}+{1'b0,a,b,a,b}+33'(i[0])};

endmodule
