module k2(input c, r, s, input d, e, output logic q, p, w); always @(posedge c or posedge r) if (r) q <= 0; else if (e) q <= d; always @(posedge s) p <= q; always @(posedge r) w <= p; endmodule
