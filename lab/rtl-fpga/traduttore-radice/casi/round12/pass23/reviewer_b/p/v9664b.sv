module leaf(input clk); logic [7:0] q; task tk(input [7:0] x); q<=x+q; endtask function automatic logic [7:0] g(); return q; endfunction endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
leaf l1(clk); leaf l2(clk); always_ff @(posedge clk) begin if(i[0]) l1.tk(a); l2.tk(b); end always_comb y={l1.q,l2.g()}; logic [7:0] q1,q2; always_ff @(posedge clk) begin if (i[0]) q1<=a+q1; q2<=b+q2; end assign r={q1,q2};

endmodule
