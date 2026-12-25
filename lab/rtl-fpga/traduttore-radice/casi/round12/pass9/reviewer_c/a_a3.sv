module a3(input clk, input [3:0] a, b, input [1:0] sel, input [2:0] x,y,z, input we, output logic [47:0] m, output logic [47:0] n);
 always_ff @(posedge clk) if (we) m[a*3 +: 1] <= x[0];
 always_ff @(posedge clk) m[b*3+1 +: 2] <= y[1:0];
 always_ff @(posedge clk) n[(sel[0]? 6*a[2:0] : 6*b[2:0]+3'd3) +: 2] <= z[1:0];
 always_ff @(posedge clk) n[3*a+2 +: 1] <= z[2];
endmodule
