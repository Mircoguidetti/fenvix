module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire p,q,s,t2; nand g1(p,a[0],a[1],a[2]); nor(q,a[0],b[0]); xnor #1 g3(s,a[0],b[1],b[2]); not (t2,b[5]); wire [7:0] z; and an[7:0](z,a,b); wire [7:0] v; buf bf[7:0](v,i[0]);
assign y={p,q,s,t2,z,v}; assign r={~&a[2:0],~(a[0]|b[0]),~(a[0]^b[1]^b[2]),~b[5],a&b,{8{i[0]}}};

endmodule
