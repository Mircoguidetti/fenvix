module leaf(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] q; task tk(input [7:0] x); q<=x+o; endtask always_ff @(posedge clk) begin tk(a); o<=q; end endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] o1,o2; leaf l1(clk,a,o1); leaf l2(clk,b,o2); assign y={o1,o2}; logic [7:0] q1,q2,p1,p2; always_ff @(posedge clk) begin q1<=a+p1; p1<=q1; q2<=b+p2; p2<=q2; end assign r={p1,p2};

endmodule
