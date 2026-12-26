module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0][7:0] m[16]; logic [31:0] n[16]; always_ff @(posedge clk) for(int k=0;k<4;k++) if(b[k]) m[a[3:0]][k]<=w[8*k+:8]; always_ff @(posedge clk) n[a[3:0]]<= (n[a[3:0]]&~{{8{b[3]}},{8{b[2]}},{8{b[1]}},{8{b[0]}}})|(w&{{8{b[3]}},{8{b[2]}},{8{b[1]}},{8{b[0]}}}); assign y=m[a[7:4]]; assign r=n[a[7:4]];

endmodule
