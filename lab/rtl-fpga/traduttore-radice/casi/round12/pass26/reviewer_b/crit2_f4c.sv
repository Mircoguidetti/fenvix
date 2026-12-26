//C clk=2,ck2=6@1
module f4c(input clk, ck2, input [7:0] d, output logic [7:0] q);
 always_ff @(posedge clk) begin automatic logic a = ck2; if (a) q <= d; end
endmodule
