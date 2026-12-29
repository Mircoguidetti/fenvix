module t(input clk, ck2, input d, input e, output logic q, output logic r);
 logic a, en; always @(posedge clk) a = d; always @(negedge ck2) en <= e;
 always_latch if (en) q = a; always @(posedge clk) r <= q;
endmodule
