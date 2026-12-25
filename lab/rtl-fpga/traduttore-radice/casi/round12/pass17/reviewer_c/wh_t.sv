module t(input clk, input c, input [2:0] s, input [7:0] d, e, output logic [7:0] y);
 logic g; always_ff @(posedge clk) g <= ~g;
 logic [7:0] a0 [2];
 logic [7:0] a1 [2];
 logic [7:0] a2 [2];
 logic [7:0] a3 [2];
 always_ff @(posedge g) begin for (int i = 0; i < 70; i++) begin a1 <= a3; a1 <= '{a1[0], a3[s % 2]}; end
  a1 <= a0;
  a1[1] <= a2[0]; end
 always_ff @(posedge g) begin if (c) a2 <= '{8'(a3 == a3), a2[1]}; else a2 <= '{default: a2[1]}; end
 always_ff @(posedge clk) begin a3 <= '{default: a1[0]}; end
 assign a0 = a3;
 assign y = a0[s % 2] ^ a1[s % 2] ^ a2[0] ^ a3[0];
endmodule
