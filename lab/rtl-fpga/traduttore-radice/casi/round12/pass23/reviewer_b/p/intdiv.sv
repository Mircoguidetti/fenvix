module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y = sa / sb; logic [8:0] A,B; logic neg; logic [63:0] q; always_comb begin A = sa[7]? 9'(-{sa[7],sa}) : {1'b0,sa}; B=sb[7]?9'(-{sb[7],sb}):{1'b0,sb}; neg=sa[7]^sb[7]; q= sb==0?0:A/B; r=neg? -q : q; end

endmodule
