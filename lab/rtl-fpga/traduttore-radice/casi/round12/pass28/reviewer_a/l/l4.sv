//C clk=2
module l4(input clk, input [4:0] i, input we, input [7:0] d, output logic [7:0] q);
 int k; logic [7:0] m [8]; always_ff @(posedge clk) begin k = i; if (k >= 0 && k < 8) m[k] <= d; end assign q = m[i[2:0]];
endmodule
