//C clk=4,ck2=4@1
module k4(input clk, ck2, input [7:0] d, output logic [7:0] q);
  logic l; always_latch if (ck2) l = d[0]; always_ff @(posedge clk   ) if (l) q <= d;
endmodule
