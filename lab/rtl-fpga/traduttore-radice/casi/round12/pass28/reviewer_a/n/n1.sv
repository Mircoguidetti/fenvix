//C clk=2,cc=4@1
module n1(input clk, input [1:0] a, input cc, output logic [7:0] o);
 logic g; always @(cc or a) if (!cc) g = a[0]; logic r; always_ff @(posedge clk) r <= a[1];
 wire c2 = r ? cc & g : 1'b0; always_ff @(posedge c2) o <= o + 1;
endmodule
