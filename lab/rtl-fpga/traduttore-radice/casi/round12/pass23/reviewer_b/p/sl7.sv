module c(input clk, input [7:0] d, output logic [7:0] q[3]); always_ff @(posedge clk) begin q[0]<=d; q[1]<=q[0]; q[2]<=q[1]; end endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q[2][3]; c u0(clk,a,q[0]); c u1(clk,b,q[1]); assign y={q[0][2],q[1][1]}; logic [7:0] p1,p2,p3,s1,s2; always_ff @(posedge clk) begin p1<=a;p2<=p1;p3<=p2;s1<=b;s2<=s1; end assign r={p3,s2};

endmodule
