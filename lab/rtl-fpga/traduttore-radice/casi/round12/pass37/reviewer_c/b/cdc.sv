module sync #(parameter int W=1, N=2, parameter logic [W-1:0] RV='0) (input logic clk, rst_n, input logic [W-1:0] d, output logic [W-1:0] q);
  logic [N-1:0][W-1:0] s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= {N{RV}}; else s <= {s[N-2:0], d}; assign q = s[N-1]; endmodule
module cdc_hs #(parameter int W=12) (input logic ca, ra, input logic va, input logic [W-1:0] da, output logic rdya, input logic cb, rb, output logic vb, output logic [W-1:0] db, input logic rdyb);
  logic req, ack, rs, as, rs_q; logic [W-1:0] h;
  sync u1(.clk(cb), .rst_n(rb), .d(req), .q(rs)); sync #(.N(3)) u2(.clk(ca), .rst_n(ra), .d(ack), .q(as));
  assign rdya = req == as;
  always_ff @(posedge ca or negedge ra) if (!ra) begin req<=0; h<='0; end else if (va&&rdya) begin req<=~req; h<=da; end
  always_ff @(posedge cb or negedge rb) if (!rb) begin ack<=0; vb<=0; db<='0; rs_q<=0; end else begin rs_q<=rs; if (rs!=rs_q) begin vb<=1; db<=h; end else if (vb && rdyb) begin vb<=0; ack<=rs; end end
endmodule
