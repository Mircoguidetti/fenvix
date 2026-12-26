interface bi #(parameter type T=logic [7:0], parameter N=2)(input clk); T [N-1:0] d; logic [$clog2(N):0] c; always_comb begin c=0; for(int k=0;k<N;k++) c+=d[k][0]; end endinterface
module q #(parameter N=3)(bi b, input [7:0] a); for(genvar g=0;g<N;g++) assign b.d[g]=a>>g; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
bi #(.N(3),.T(logic [3:0])) bb(clk); q #(3) qq(bb,a); assign y={bb.c,bb.d}; assign r={3'(a[0]+a[1]+a[2]),a[5:2],a[4:1],a[3:0]};

endmodule
