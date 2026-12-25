module a4(input clk, input [2:0] a, b, input [3:0] d, input [1:0] w, output logic [3:0] y, output logic [31:0] m);
 logic [7:0][3:0] t;
 always_comb begin t[a][1:0] = 0; t = '0; t[a] = d; if (w[0]) t[b][2:1] = d[3:2]; end
 for (genvar i=0;i<2;i++) always_ff @(posedge clk) if (w[i]) m[{a, 2'(i*2)} +: 2] <= t[b][2*i+:2];
 always_ff @(posedge clk) y <= t[a] ^ m[{b,2'b0}+:4];
endmodule
