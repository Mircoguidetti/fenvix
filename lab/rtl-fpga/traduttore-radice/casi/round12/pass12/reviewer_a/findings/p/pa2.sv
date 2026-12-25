module pa2(input clk, input we, input [7:0] wa, input [31:0] wd, key, output logic hit, output logic [7:0] idx, output logic [255:0] mv);
 logic [31:0] cam [256]; logic [255:0] vld; always_ff @(posedge clk) if (we) begin cam[wa] <= wd; vld[wa] <= 1; end
 always_comb begin hit = 0; idx = 0; for (int i=0;i<256;i++) begin mv[i] = vld[i] && cam[i] == key; if (mv[i]) begin hit = 1; idx = i; end end end
endmodule
