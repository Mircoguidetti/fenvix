module n9(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8]; wire [3:0] p = a[2:0] + 1;
 always_ff @(posedge clk) m[p] <= d;
 assign o = m[a[5:3]];
endmodule
