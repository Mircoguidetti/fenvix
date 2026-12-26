module n1(input clk, input we, input [31:0] ad, input [31:0] d, output logic [31:0] q);
 logic [31:0] r [32];
 always_ff @(posedge clk) if (we) begin if (ad[31:12] == 20'h40000 && ad[11:2] < 32) r[ad[11:2]] <= d; end
 assign q = r[ad[6:2]];
endmodule
