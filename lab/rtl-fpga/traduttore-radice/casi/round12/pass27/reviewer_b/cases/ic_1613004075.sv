//C clk=4@0 rst
module K2(input ck, input ck2, input rn, input [7:0] d, output logic [7:0] q); logic [7:0] g1, g2; logic [7:0] n; always_ff @(posedge ck or negedge rn) if (!rn) n <= 0; else n <= n + d; always_ff @(posedge ck2 or negedge rn) if (!rn) {q, g2, g1} <= 0; else {q, g2, g1} <= {g2, g1, n ^ (n >> 1)}; endmodule
module K3(input ck, input ck2, input rn, input [7:0] d, output logic [7:0] q); logic [7:0] g1, g2; logic [7:0] n; always_ff @(posedge ck or negedge rn) if (!rn) n <= 0; else n <= n + d; always_ff @(posedge ck2 or negedge rn) if (!rn) {q, g2, g1} <= 0; else {q, g2, g1} <= {g2, g1, n ^ (n >> 1)}; endmodule
module case_1613004075(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [87:0] o, output [0:0] p); wire rst_n = ~rst;
logic [7:0] la0 [0:3]; logic [1:0] lw0; logic [7:0] ld0; logic le0; always_ff @(posedge clk) begin lw0 <= 2'(a); ld0 <= (b - b); le0 <= (en & a[2]); end for (genvar g = 0; g < 4; g++) begin : lg0 wire ws = le0 & (lw0 == g) & ~clk; always_latch if (ws) la0[g] <= ld0; end
wire [7:0] w0_ = (la0[2'({a[3:0], b[7:4]})] ^ la0[2]);
logic [7:0] q1; always_ff @(posedge clk) q1 <= (q1 & w0_);
logic [7:0] sr1, so1; logic [2:0] sc1; logic sm1, sk1; wire se1 = f; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sk1 <= 0; sc1 <= 0; end else if (se1) begin sk1 <= ~sk1; if (sk1) sc1 <= sc1 + 1; end always_ff @(posedge sk1) sr1 <= {sr1[6:0], sm1}; always_ff @(negedge sk1 or negedge rst_n) if (!rst_n) so1 <= 8'hA5; else so1 <= sc1 == 7 ? {w0_[1:0], q1[7:4]} : so1 << 1; assign sm1 = so1[7];
wire [7:0] w1_ = sr1;
logic [7:0] la2 [0:3]; logic [1:0] lw2; logic [7:0] ld2; logic le2; always_ff @(posedge clk) begin lw2 <= 2'({a[1:0], q1[7:4]}); ld2 <= (w0_ ^ b); le2 <= !en; end for (genvar g = 0; g < 4; g++) begin : lg2 wire ws = le2 & (lw2 == g) & ~clk; always_latch if (ws) la2[g] <= ld2; end
wire [7:0] w2_ = (la2[2'(w1_)] ^ la2[2]);
wire [7:0] k2; K2 k2_i(clk, clk, rst_n, (q1 - q1), k2);
wire [7:0] k3; K3 k3_i(clk, clk, rst_n, w2_, k3);
wire [7:0] w3_ = k3;
logic [7:0] q4 = 8'd1; always_ff @(negedge clk or negedge rst_n) if (!rst_n) q4 <= 8'd150; else q4 <= (w1_ + w0_);
wire [7:0] w4_ = q4;
function automatic logic k5_f(input logic x, input logic y); return x & y; endfunction logic k5_l; always_latch if (!clk) k5_l = !en; wire k5 = k5_f(clk, k5_l);
wire [7:0] w5_ = w4_;
logic [7:0] q6 = 8'd47; always_ff @(negedge k5 or negedge rst_n) if (!rst_n) q6 <= 8'd187; else if (w5_[0]) q6 <= w4_;
assign o = {w0_, q1, w1_, w2_, k2, k3, w3_, q4, w4_, w5_, q6}; assign p = {1'b0};
endmodule
