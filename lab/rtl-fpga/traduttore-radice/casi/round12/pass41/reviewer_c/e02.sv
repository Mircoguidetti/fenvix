// conditions across: iff events, async set & reset, sync reset with priority, enable chains, negedge regs, ddr output, two clocks same freq with phase
module e02 (input logic ck, ckb, arn, asn, sr, ce, input logic [7:0] d, output logic [7:0] q, qn, qd, output logic dd, output logic [7:0] cnt, output logic tc);
  always_ff @(posedge ck or negedge arn or negedge asn) if (!arn) q <= 8'h00; else if (!asn) q <= 8'hff; else if (sr) q <= 8'h55; else if (ce) q <= d;
  always_ff @(negedge ck) qn <= q; always_ff @(posedge ckb iff ce) qd <= qn ^ d;
  logic dp, dn; always_ff @(posedge ck) dp <= d[0]; always_ff @(negedge ck) dn <= d[1]; assign dd = ck ? dp : dn;
  always_ff @(posedge ck or posedge sr) if (sr) cnt <= '0; else if (tc) cnt <= '0; else cnt <= cnt + 1; assign tc = cnt >= d && ce;
endmodule
