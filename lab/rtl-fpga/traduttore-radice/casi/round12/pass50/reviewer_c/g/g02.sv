// bind of a performance counter and a checker in every PE, with parameters taken from the target, counters gathered through hierarchical names
module pc #(parameter int W = 8, ID = 0) (input logic clk, rst_n, a, b, input logic [W-1:0] v); logic [15:0] c; logic [W-1:0] mx; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 16'(ID); mx <= '0; end else begin if (a && !b) c <= c + 1; if (v > mx) mx <= v; end endmodule
module pe #(parameter int W = 8, K = 0) (input logic clk, rst_n, input logic v, r, input logic [W-1:0] d, output logic o, output logic [W-1:0] q); logic st; assign o = st; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= 0; q <= '0; end else if (!st || r) begin st <= v; if (v) q <= d + W'(K); end endmodule
bind pe pc #(.W(W), .ID(K * 3)) u_pc (.clk, .rst_n, .a(st), .b(r), .v(q));
module g02 #(parameter int N = 4) (input logic clk, rst_n, v, r, input logic [7:0] d, output logic [7:0] q, output logic ov, output logic [15:0] tot, output logic [N-1:0][7:0] mx);
  for (genvar i = 0; i < N; i++) begin : g logic iv, ir, o; logic [7:0] id, od; if (i == 0) begin assign iv = v, id = d; end else begin assign iv = g[i-1].o, id = g[i-1].od; end if (i == N - 1) assign ir = r; else assign ir = !g[i+1].o || g[i+1].ir; pe #(.W(8), .K(i)) p (.clk, .rst_n, .v(iv), .r(ir), .d(id), .o(o), .q(od)); assign mx[i] = g[i].p.u_pc.mx; end
  assign q = g[N-1].od, ov = g[N-1].o; always_comb tot = g[0].p.u_pc.c + g[1].p.u_pc.c + g[2].p.u_pc.c + g[3].p.u_pc.c;
endmodule
