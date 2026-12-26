module n4(input clk, input we, input [31:0] ad, input [31:0] d, output logic [31:0] q);
 logic [31:0] r [32]; wire [9:0] w = ad[11:2];
 always_ff @(posedge clk) if (we && w < 32) r[w] <= d;
 assign q = r[ad[6:2]];
endmodule
