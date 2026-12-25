module aa7(input clk, input [7:0] a, input [31:0] d, output logic [31:0] y);
 logic [31:0] m [0:3]; logic [7:0] p; always_comb p[2:0] = a[2:0];
 always_comb p[7:3] = y[4:0];
 always_ff @(posedge clk) begin m[p[2:0]] <= d;  y <= m[a[1:0]] + p; end
endmodule
