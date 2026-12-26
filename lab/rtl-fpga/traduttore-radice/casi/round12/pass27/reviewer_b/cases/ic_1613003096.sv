//C clk=4@0 rst
module In0(input logic kk, input logic [7:0] dd = 8'd86, input logic ee = 1'b1, output logic [7:0] q, z); assign z = dd + 1; always_ff @(posedge kk) if (ee) q <= dd + z; endmodule
module K1(input ck, input ck2, input rn, input [7:0] d, output logic [7:0] q); logic [7:0] g1, g2; logic [7:0] n; always_ff @(posedge ck or negedge rn) if (!rn) n <= 0; else n <= n + d; always_ff @(posedge ck2 or negedge rn) if (!rn) {q, g2, g1} <= 0; else {q, g2, g1} <= {g2, g1, n ^ (n >> 1)}; endmodule
module M2 #(parameter A = 3, D = 8)(input wk, rk, input we, re, input [1:0] be, input [A-1:0] wa, ra, input [15:0] wd, output logic [15:0] rd, output [15:0] pk);
  logic [15:0] m [0:D-1]; 
  always_ff @(posedge wk) if (we) begin if (be[0]) m[wa] <= wd; end
  always @(negedge rk) if (re && ra != wa) m[ra] <= wd ^ m[wa];
  always_latch if (!rk) rd = m[ra]; assign pk = m[6];
endmodule
module K3(input ck, input ck2, input rn, input [7:0] d, output logic [7:0] q); logic [7:0] g1, g2; logic [7:0] n; always_ff @(posedge ck or negedge rn) if (!rn) n <= 0; else n <= n + d; always_ff @(posedge ck2 or negedge rn) if (!rn) {q, g2, g1} <= 0; else {q, g2, g1} <= {g2, g1, n ^ (n >> 1)}; endmodule
module K5 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module case_1613003096(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [95:0] o, output [1:0] p); wire rst_n = ~rst;
wire [7:0] nz0, nq0; if (1) begin : nb0 wire kk = clk; wire [7:0] dd = a; wire ee = b[4]; In0 u(.*, .q(nq0), .z(nz0)); end
wire [7:0] w0_ = (nq0 ^ nz0);
wire [7:0] k1; K1 k1_i(clk, clk, rst_n, b, k1);
wire [15:0] m2, m2_p; M2 m2_i(.wk(clk), .rk(clk), .we(a[3]), .re(!en), .be({!f, k1[4]}), .wa((w0_ & k1)), .ra(w0_), .wd({(b | b), b}), .rd(m2), .pk(m2_p));
wire [7:0] m2_l = m2[7:0], m2_h = m2[15:8], m2_k = m2_p[7:0] ^ m2_p[15:8];
wire [7:0] w1_ = m2_k;
wire [7:0] k3; K3 k3_i(clk, clk, rst_n, k1, k3);
wire [7:0] w2_ = k3;
logic [7:0] la3 [0:3]; logic [1:0] lw3; logic [7:0] ld3; logic le3; always_ff @(posedge clk) begin lw3 <= 2'({w0_[3:0], w2_[7:4]}); ld3 <= (k3 - a); le3 <= en; end for (genvar g = 0; g < 4; g++) begin : lg3 wire ws = le3 & (lw3 == g) & ~clk; always_latch if (ws) la3[g] <= ld3; end
wire [7:0] w3_ = (la3[2'(k1)] ^ la3[2]);
logic [7:0] q4 = 8'd211; always_ff @(posedge clk) if (en) q4 <= (w0_ + k1);
wire [7:0] w4_ = q4;
wire k5; K5 #(2) k5_i(.ck(clk), .an(rst_n), .rn(k5));
logic [7:0] q6; always_ff @(negedge clk or negedge rst_n) if (!rst_n) q6 <= 8'd249; else if (en) q6 <= (en ? m2_l : m2_h);
assign o = {w0_, k1, m2_l, m2_h, m2_k, w1_, k3, w2_, w3_, q4, w4_, q6}; assign p = {1'b0, k5};
endmodule
