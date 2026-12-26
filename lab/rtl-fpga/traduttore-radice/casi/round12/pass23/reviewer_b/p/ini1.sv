module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [15:0] T[8]='{1,22,333,4444,5555,666,77,8}; logic [15:0] m[8]; logic [15:0] s; initial begin s=0; for(int k=0;k<8;k++) begin m[k]=T[7-k]; s=s+T[k]*k; end end always_ff @(posedge clk) if (b[0]) m[j]<=a; else s<=s+m[i]; assign y={m[i],s}; logic [15:0] n[8]='{8,77,666,5555,4444,333,22,1}; logic [15:0] u=16'(22+666+3*4444+4*5555+5*666+6*77+56); always_ff @(posedge clk) if (b[0]) n[j]<=a; else u<=u+n[i]; assign r={n[i],u};

endmodule
