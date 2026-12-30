// clock gate with test enable, divided clock, clock mux glitch free, reset synchroniser, scan chain
module icg (input ck, en, te, output gck); reg l; always @(ck or en or te) if (!ck) l <= en | te; assign gck = ck & l; endmodule
module rsync (input ck, arn, output srn); reg [1:0] f; always @(posedge ck, negedge arn) if (!arn) f <= 0; else f <= {f[0], 1'b1}; assign srn = f[1]; endmodule
module b04 (input logic ck, ck2, arn, en, te, si, sel, input logic [3:0] d, output logic [3:0] q, qd, output logic so, output logic [7:0] n, output logic div);
  logic g, srn, cks; icg u (.ck, .en, .te, .gck(g)); rsync r (.ck, .arn, .srn);
  always_ff @(posedge g or negedge srn) if (!srn) q <= 0; else q <= te ? {q[2:0], si} : d; assign so = q[3];
  always_ff @(posedge ck or negedge srn) if (!srn) div <= 0; else div <= ~div;
  always_ff @(posedge div or negedge srn) if (!srn) qd <= 0; else qd <= qd + q;
  logic a1, a2, b1, b2;
  always_ff @(posedge ck or negedge arn) if (!arn) a1 <= 0; else a1 <= ~sel & ~b2; always_ff @(negedge ck or negedge arn) if (!arn) a2 <= 0; else a2 <= a1;
  always_ff @(posedge ck2 or negedge arn) if (!arn) b1 <= 0; else b1 <= sel & ~a2; always_ff @(negedge ck2 or negedge arn) if (!arn) b2 <= 0; else b2 <= b1;
  assign cks = a2 & ck | b2 & ck2;
  always_ff @(posedge cks or negedge arn) if (!arn) n <= 0; else n <= n + 1;
endmodule
