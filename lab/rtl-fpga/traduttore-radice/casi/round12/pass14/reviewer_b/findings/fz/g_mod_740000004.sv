//C clk=2
module g_mod_740000004_l #(parameter W = 4, parameter int M = 5, parameter logic signed [5:0] S = -6'sd6, localparam N = W + M)(input clk, input [W-1:0] a, input [N-1:0] b, output logic [N-1:0] q, output signed [W-1:0] y);
 logic [N-1:0] st = S; generate case (M % 3) 0: begin : g always_ff @(posedge clk) st <= st | a; end 1: begin : g always_ff @(posedge clk) if (b[0]) st <= {st[N-2:0], ^a}; end default: begin : g logic [N-1:0] t; always_comb t = b - S; always_ff @(posedge clk) st <= t; end endcase endgenerate
 always_ff @(posedge clk) q <= st - a; assign y = a >>> b[1:0]; endmodule
module g_mod_740000004_m #(parameter W = 8, K = 2)(input clk, input [W-1:0] v [0:3], input [7:0] x, output logic [W-1:0] z [0:3], output [15:0] p);
 wire [W+1-1:0] q [K]; wire signed [W+2:0] y [K]; for (genvar i = 0; i < K; i++) begin : s if (i % 2 == 1) begin : e g_mod_740000004_l #(.W(W), .M(1)) u(.clk(~clk), .a(v[i + 0]), .b($signed(x)), .q(q[i]), .y(y[i])); end else begin : e g_mod_740000004_l #(8, 1, i - 2) u(clk, $signed(x[3:0]), x, q[i], y[i][5:0]); assign y[i][W+2:6] = '0; end end
 always_ff @(posedge clk) begin z <= v; z[x[1:0]] <= q[x[0] % K] ^ y[0]; end assign p[7:0] = q[K-1]; g_mod_740000004_l #(.W(2), .M(3)) w[0:3](.clk, .a(x), .b({4{x[4:0]}}), .q(), .y(p[15:8])); endmodule
module g_mod_740000004(input clk, input [7:0] d, e, output [103:0] o);
 logic [7:0] v [3:0]; always_ff @(posedge clk) begin v[0 + 32'(e[1:0])] <= d; v[3] <= e; end wire [7:0] z [2][3:0]; wire [15:0] p [1:0];
 for (genvar g = 0; g < 2; g++) begin : m g_mod_740000004_m #(.W(8), .K(g + 3)) u(.clk(clk), .v(v), .x(g ? d : p[1][7:0]), .z(z[g]), .p(p[g])); end
 assign o = {z[0][0], z[0][1], z[0][2], z[0][3], z[1][0], z[1][1], z[1][2], z[1][3], p[0], p[1], 8'(m[0].u.w[2].st)}; endmodule
