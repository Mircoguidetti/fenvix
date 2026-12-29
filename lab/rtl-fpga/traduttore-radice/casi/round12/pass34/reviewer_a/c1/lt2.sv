module t(input clk, input d, input e, output logic q, output logic r);
 logic a, en; wire a2 = a ^ e; always @(posedge clk) a = d; always @(posedge clk) en <= e;
 always_latch if (en & !e) q = a2; always @(posedge clk) r <= q;
endmodule
