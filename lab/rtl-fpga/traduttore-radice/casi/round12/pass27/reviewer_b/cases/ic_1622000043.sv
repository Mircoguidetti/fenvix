//N
// round12/pass19/reviewer_c/g/cx9.sv t
module case_1622000043(input [3:0] a, output reg q);
always_comb if (a[1:0] + 2'b0x) q = 1; else q = 0;
endmodule

