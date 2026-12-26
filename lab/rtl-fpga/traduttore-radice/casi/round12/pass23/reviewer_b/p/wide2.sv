module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic signed [79:0] p,q,m; always_comb begin p={sa,w,a,w}; q={{40{sb[7]}},sb,w}; if (q==0) q=1; m=p*q; y=m[79:16]; end
logic [159:0] ap; always_comb begin ap={{80{p[79]}},p}*{{80{q[79]}},q}; r=ap[79:16]; end

endmodule
