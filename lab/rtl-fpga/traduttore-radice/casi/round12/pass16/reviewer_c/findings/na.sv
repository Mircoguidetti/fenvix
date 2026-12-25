module na(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8:1]; always_ff @(posedge clk) m[a[2:0]] <= d;
 assign o = m[a[5:3]];
endmodule
