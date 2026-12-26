module t(input clk, input [255:0] a, output logic v, output logic [7:0] z); always_ff @(posedge clk) begin z<=0; v<=0; for (int i=0;i<256;i++) if (a[i]) begin z<=i; v<=1; break; end end endmodule
