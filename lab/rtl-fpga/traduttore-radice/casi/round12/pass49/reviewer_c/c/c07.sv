//C c07 clk=2
// clock enables made by gating cells in a generate, per-lane, with test bypass; negedge read; power domains isolation
module cg(input logic clk, en, se, output logic g); logic q; always_latch if (~clk) q <= en | se; assign g = q & clk; endmodule
module c07 #(parameter N = 4)(input logic clk, rst_n, se, input logic [N-1:0] en, iso, input logic [N-1:0][15:0] a, b, output logic signed [N-1:0][31:0] p, output logic [N-1:0][15:0] rq, input logic [N-1:0] we, input logic [2:0] wa, ra, output logic [3:0] act);
  logic [N-1:0] g;
  for (genvar i = 0; i < N; i++) begin : l
    cg c(.clk, .en(en[i]), .se, .g(g[i])); logic signed [15:0] x, y; logic [15:0] rf [8]; logic v;
    always_ff @(posedge g[i] or negedge rst_n) if (!rst_n) begin x <= 0; y <= 0; v <= 0; end else begin x <= a[i]; y <= b[i]; v <= en[i]; end
    always_ff @(posedge g[i]) if (v) p[i] <= x * y;
    always_ff @(posedge g[i]) if (we[i]) rf[wa] <= a[i] ^ b[i];
    always_ff @(negedge clk) rq[i] <= iso[i] ? 16'h0 : rf[ra];
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) act <= 0; else act <= 4'($countones(en));
endmodule
