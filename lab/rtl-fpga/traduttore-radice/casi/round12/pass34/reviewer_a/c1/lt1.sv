module t(input clk, input d, input e, output logic q, output logic r);
 logic a, en; always @(posedge clk) a = d; always @(posedge clk) en <= !en;
 always @* if (en) q = a; always @(posedge clk) r <= q;
endmodule
