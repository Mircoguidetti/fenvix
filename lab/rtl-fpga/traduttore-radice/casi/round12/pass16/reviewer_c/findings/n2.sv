module n2(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [9:0] m; always_ff @(posedge clk) m[a[3:0]] <= d[0];
 assign o = m[7:0]^m[9:8];
endmodule
