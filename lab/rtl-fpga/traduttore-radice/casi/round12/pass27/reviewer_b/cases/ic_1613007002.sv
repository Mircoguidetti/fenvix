//C clk=4@0,ck=4@1 rst
module K2 #(parameter N = 3)(input ck, input rn, output logic g); logic [1:0] n; always_ff @(posedge ck or negedge rn) if (!rn) begin n <= 0; g <= 0; end else if (n == N - 1) begin n <= 0; g <= ~g; end else n <= n + 1; endmodule
module case_1613007002(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [63:0] o, output [1:0] p); wire rst_n = ~rst;
logic [7:0] la0 [0:3]; logic [1:0] lw0; logic [7:0] ld0; logic le0; always_ff @(posedge clk) begin lw0 <= 2'(((f ^ b[6]) ? b : a)); ld0 <= ((f ^ a[6]) ? a : a); le0 <= f; end for (genvar g = 0; g < 4; g++) begin : lg0 wire ws = le0 & (lw0 == g) & ~clk; always_latch if (ws) la0[g] <= ld0; end
wire [7:0] w0_ = (la0[2'(b)] ^ la0[2]);
logic [7:0] g1_q [0:2]; wire [2:0] g1_k = {clk, clk, ck};
for (genvar g = 0; g < 3; g++) begin : g1 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge g1_k[g] or negedge rst_n) if (!rst_n) g1_q[g] <= 8'(g * 7); else if (b[3]) g1_q[g] <= (w0_ & w0_) + t; end
  else begin : o always_ff @(posedge ck) g1_q[g] <= (w0_ & w0_) ^ t; end
  always_latch if (g1_k[g] ^ g[0]) t = a; end
wire [7:0] w1_ = g1[2].t;
wire k2; K2 #(1) k2_i(.ck(clk), .rn(rst_n), .g(k2));
wire [7:0] w2_ = w1_;
logic [7:0] q3 = 8'd16; always_ff @(negedge clk or negedge rst_n) if (!rst_n) q3 <= 8'd73; else q3 <= {q3[1:0], w1_[7:4]};
assign o = {w0_, g1_q[0], g1_q[1], g1_q[2], g1[2].t, w1_, w2_, q3}; assign p = {1'b0, k2};
endmodule
