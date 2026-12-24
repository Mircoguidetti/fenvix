module t(input clk, input [7:0] a, b, input s, u, output logic [7:0] y);
 logic [7:0] p [4]; // pipeline comb chain in an array
 assign p[0] = a; for (genvar g=1; g<4; g++) assign p[g] = p[g-1] + b;
 always_ff @(posedge clk) y <= p[3];
endmodule
