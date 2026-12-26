//C clk=4@0,ck=4@1 rst
module K2 #(parameter N = 3)(input ck, input rn, output logic g); logic [1:0] n; always_ff @(posedge ck or negedge rn) if (!rn) begin n <= 0; g <= 0; end else if (n == N - 1) begin n <= 0; g <= ~g; end else n <= n + 1; endmodule
module case_1613004106(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [71:0] o, output [1:0] p); wire rst_n = ~rst;
logic [3:0][7:0] g1_q;
for (genvar g = 0; g < 4; g++) begin : g1 logic [7:0] t; if (g[0] == 0) begin : e always_ff @(posedge ck or negedge rst_n) if (!rst_n) g1_q[g] <= 8'(g * 7); else if (!en) g1_q[g] <= {b[3:0], b[7:4]} + t; end
  else begin : o always_ff @(posedge ck) g1_q[g] <= {b[3:0], b[7:4]} ^ t; end
  assign t = g1_q[g] >> 1; end
wire [7:0] w0_ = g1[3].t;
wire k2; K2 #(3) k2_i(.ck(ck), .rn(rst_n), .g(k2));
wire [7:0] w1_ = w0_;
logic [7:0] la2 [0:3]; logic [1:0] lw2; logic [7:0] ld2; logic le2; always_ff @(posedge ck) begin lw2 <= 2'(a); ld2 <= ((en ^ b[3]) ? g1_q[1] : g1_q[2]); le2 <= g1_q[0][1]; end for (genvar g = 0; g < 4; g++) begin : lg2 wire ws = le2 & (lw2 == g) & ~ck; always_latch if (ws) la2[g] <= ld2; end
wire [7:0] w2_ = (la2[2'((g1_q[2] | b))] ^ la2[2]);
logic [7:0] q3; always_ff @(posedge k2) q3 <= (g1_q[0] | w2_);
assign o = {g1_q[0], g1_q[1], g1_q[2], g1_q[3], g1[3].t, w0_, w1_, w2_, q3}; assign p = {1'b0, k2};
endmodule
