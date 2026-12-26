//C clk=2,ck2=2
module g6a(input clk, ck2, input [7:0] d, output logic [7:0] q);
 always_ff @(posedge clk) for (int i=0;i<8;i++) if (ck2 ^ d[i]) q[i] <= d[7-i];
endmodule
