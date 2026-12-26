//C clk=2,ck2=6@1
module g1c(input clk, ck2, input [7:0] d, output logic [7:0] q);
 always_ff @(posedge clk or posedge d[7]) if (d[7]) q <= 0; else if (ck2) q <= d;
endmodule
