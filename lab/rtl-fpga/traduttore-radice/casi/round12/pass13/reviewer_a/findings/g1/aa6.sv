module aa6(input clk, input [7:0] a, input [31:0] d, output logic [31:0] y);
 logic [31:0] m [0:3]; logic [7:0] p; always_comb p[2:0] = a[2:0];
 always_comb p[7:3] = m[0][4:0];
 always_comb begin m[0] = 0; m[1] = d; m[2] = d; m[3] = d; m[p[2:0]] = 5; end
 always_ff @(posedge clk) y <= m[a[1:0]] + p;
endmodule
