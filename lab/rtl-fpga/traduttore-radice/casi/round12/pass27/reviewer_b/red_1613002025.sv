
module case_1613002025(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [79:0] o, output [0:0] p); wire rst_n = ~rst;
logic [0:1][7:0] g1_q; wire [1:0] g1_k = {clk, clk};
for (genvar g = 0; g < 2; g++) begin : g1 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge g1_k[g] or negedge rst_n) if (!rst_n) g1_q[g] <= 8'(g * 7); else if (f) g1_q[g] <= g1_q[(g + 1) % 2] + t; end
  always_latch if (g1_k[g] ^ g[0]) t = b; end
wire [7:0] w0_ = g1[1].t;
wire k2 = w0_[5] ? ck : clk;
logic [7:0] q3; always_ff @(posedge k2 or negedge rst_n) if (!rst_n) q3 <= 8'd209; else q3 <= (w0_ ^ a);
assign o = {q3}; assign p = {1'b0};
endmodule
