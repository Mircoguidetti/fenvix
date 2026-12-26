//C clk=4,ck2=2
module g3b(input clk, ck2, input [7:0] d, output logic [7:0] q);
 logic c; always_ff @(posedge clk) c <= ~c; always_ff @(posedge c iff ck2) q <= d;
endmodule
