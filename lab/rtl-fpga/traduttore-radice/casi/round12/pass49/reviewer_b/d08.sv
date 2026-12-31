//C clk=2 rst_n
// cordic with generate and signed shifts; fft butterfly; saturating functions with parameters types
module bf #(parameter type T = logic signed [11:0], parameter S = 1) (input T ar, ai, br, bi, input signed [7:0] wr, wi, output T xr, xi, yr, yi);
 localparam W = $bits(T); logic signed [W+8:0] pr, pi; T tr, ti; function automatic T sat(input logic signed [W+1:0] v); if (v > (2 ** (W - 1)) - 1) return {1'b0, {(W-1){1'b1}}}; else if (v < -(2 ** (W - 1))) return {1'b1, {(W-1){1'b0}}}; else return v[W-1:0]; endfunction
 assign pr = br * wr - bi * wi, pi = br * wi + bi * wr; assign tr = sat(pr >>> 7), ti = sat(pi >>> 7); assign xr = sat((ar + tr) >>> S), xi = sat((ai + ti) >>> S), yr = sat((ar - tr) >>> S), yi = sat((ai - ti) >>> S); endmodule
module d08(input clk, rst_n, input signed [11:0] x, y, input [11:0] a, output logic signed [13:0] c, s, input signed [7:0] wr, wi, output logic signed [11:0] p, q, r, t);
 localparam N = 6; logic signed [13:0] X [0:N], Y [0:N]; logic signed [11:0] Z [0:N]; localparam bit signed [11:0] AT [N] = '{512, 302, 160, 81, 41, 20};
 always_comb begin X[0] = x; Y[0] = y; Z[0] = a; end
 for (genvar i = 0; i < N; i++) begin : st always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin X[i+1] <= 0; Y[i+1] <= 0; Z[i+1] <= 0; end else begin automatic logic d = Z[i][11]; X[i+1] <= d ? X[i] + (Y[i] >>> i) : X[i] - (Y[i] >>> i); Y[i+1] <= d ? Y[i] - (X[i] >>> i) : Y[i] + (X[i] >>> i); Z[i+1] <= d ? Z[i] + AT[i] : Z[i] - AT[i]; end end
 assign c = X[N], s = Y[N]; wire signed [11:0] a1, a2, a3, a4; bf #(.S(1)) u(x, y, c[13:2], s[13:2], wr, wi, a1, a2, a3, a4); wire signed [11:0] b1, b2, b3, b4; bf #(logic signed [11:0], 0) u2(.ar(a1), .ai(a2), .br(a3), .bi(a4), .wr(wi), .wi(wr), .xr(b1), .xi(b2), .yr(b3), .yi(b4)); always_ff @(posedge clk) {p, q, r, t} <= {b1, b2, b3, b4};
endmodule
