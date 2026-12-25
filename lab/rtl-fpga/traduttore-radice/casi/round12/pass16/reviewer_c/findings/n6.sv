module n6(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [3:0][7:0] m; always_ff @(posedge clk) m[a[2:0]] <= d;
 assign o = m[a[5:4]];
endmodule
