// split by instance output drives: h[0] driven by instance, registers in clocked
module sub9(input [7:0] a, output logic [7:0] b); assign b = {a[3:0],a[7:4]}; endmodule
module mx9(input clk, input rst, input [7:0] d, input [1:0] i, output logic [7:0] q, output [7:0] z);
 logic [7:0] h [0:7];
 sub9 s0(d, h[0]); sub9 s1(h[3], h[4]);
 always_ff @(posedge clk) if (rst) begin for (int k=0;k<8;k++) if (k!=0 && k!=4) h[k] <= 8'(k); end else for (int k=1;k<8;k++) if (k!=4) h[k] <= h[k-1] + (k==5 ? h[7] : 0);
 always_ff @(posedge clk) q <= h[{1'b1,i}];
 assign z = h[7];
endmodule
