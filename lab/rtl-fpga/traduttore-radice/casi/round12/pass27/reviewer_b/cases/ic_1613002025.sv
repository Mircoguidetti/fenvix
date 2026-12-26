//C clk=4@0,ck=4@1 rst

module case_1613002025(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [79:0] o, output [0:0] p); wire rst_n = ~rst;
logic [0:1][7:0] g1_q; wire [1:0] g1_k = {clk, clk};
for (genvar g = 0; g < 2; g++) begin : g1 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge g1_k[g] or negedge rst_n) if (!rst_n) g1_q[g] <= 8'(g * 7); else if (f) g1_q[g] <= g1_q[(g + 1) % 2] + t; end
  else begin : o always_ff @(negedge g1_k[g]) g1_q[g] <= g1_q[(g + 1) % 2] ^ t; end
  always_latch if (g1_k[g] ^ g[0]) t = b; end
wire [7:0] w0_ = g1[1].t;
wire k2 = w0_[5] ? ck : clk;
logic [7:0] la1 [0:3]; logic [1:0] lw1; logic [7:0] ld1; logic le1; always_ff @(posedge clk) begin lw1 <= 2'((b ^ g1_q[1])); ld1 <= (b - 8'd90); le1 <= en; end for (genvar g = 0; g < 4; g++) begin : lg1 wire ws = le1 & (lw1 == g) & ~clk; always_latch if (ws) la1[g] <= ld1; end
wire [7:0] w1_ = (la1[2'((g1_q[1] & a))] ^ la1[2]);
logic [7:0] q3; always_ff @(posedge k2 or negedge rst_n) if (!rst_n) q3 <= 8'd209; else q3 <= (w0_ ^ a);
wire [7:0] w2_ = q3;
logic [7:0] la3 [0:3]; logic [1:0] lw3; logic [7:0] ld3; logic le3; always_ff @(posedge clk) begin lw3 <= 2'(a); ld3 <= (g1[1].t - w2_); le3 <= w0_[3]; end for (genvar g = 0; g < 4; g++) begin : lg3 wire ws = le3 & (lw3 == g) & ~clk; always_latch if (ws) la3[g] <= ld3; end
wire [7:0] w3_ = (la3[2'((!f ? w2_ : w2_))] ^ la3[2]);
logic [7:0] q4; always_ff @(posedge k2 or negedge rst_n) if (!rst_n) q4 <= 8'd114; else q4 <= (w2_ & g1_q[0]);
logic [7:0] q5; always_ff @(posedge k2 or negedge rst_n) if (!rst_n) q5 <= 8'd64; else q5 <= (w3_ + g1_q[0]);
assign o = {g1_q[0], g1_q[1], g1[1].t, w0_, w1_, q3, w2_, w3_, q4, q5}; assign p = {1'b0};
endmodule
