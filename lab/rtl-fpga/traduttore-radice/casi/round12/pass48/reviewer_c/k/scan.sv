module cg (input logic ck, e, te, output logic q); logic l; always @(ck or e or te) if (!ck) l <= e | te; assign q = ck & l; endmodule
module ckmux (input logic a, b, s, rn, output logic y); logic a1, a2, b1, b2; always_ff @(posedge a or negedge rn) if (!rn) a1 <= 0; else a1 <= ~s & ~b2; always_ff @(negedge a or negedge rn) if (!rn) a2 <= 0; else a2 <= a1;
  always_ff @(posedge b or negedge rn) if (!rn) b1 <= 0; else b1 <= s & ~a2; always_ff @(negedge b or negedge rn) if (!rn) b2 <= 0; else b2 <= b1; assign y = (a & a2) | (b & b2); endmodule
module sdff #(parameter W = 4) (input logic ck, rn, se, si, input logic [W-1:0] d, output logic [W-1:0] q, output logic so); always_ff @(posedge ck or negedge rn) if (!rn) q <= '0; else q <= se ? {q[W-2:0], si} : d; assign so = q[W-1]; endmodule
module t (input logic clk, clkb, rst_n, tm, se, si, sel, input logic [3:0] en, input logic [3:0][3:0] d, output logic [3:0][3:0] q, output logic so, output logic [7:0] n, ddr);
  logic core, rn; ckmux m (.a(clk), .b(clkb), .s(sel), .rn(rst_n), .y(core)); logic [1:0] rs; logic tck; assign tck = tm ? clk : core;
  always_ff @(posedge tck or negedge rst_n) if (!rst_n) rs <= 0; else rs <= {rs[0], 1'b1}; assign rn = tm ? rst_n : rs[1]; logic [4:0] sc; assign sc[0] = si, so = sc[4];
  for (genvar i = 0; i < 4; i++) begin : g logic gk; cg c (.ck(tck), .e(en[i]), .te(tm | se), .q(gk)); sdff f (.ck(gk), .rn, .se, .si(sc[i]), .d(d[i] + q[(i+1)%4]), .q(q[i]), .so(sc[i+1])); end
  always_ff @(posedge core) n <= n + 1; logic [3:0] hi, lo; always_ff @(posedge clk) hi <= d[0]; always_ff @(negedge clk) lo <= d[1]; assign ddr = {hi, lo};
endmodule
