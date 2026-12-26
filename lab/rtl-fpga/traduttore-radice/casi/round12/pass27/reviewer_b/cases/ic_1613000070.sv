//C clk=4@0 rst
module K1 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module Mc1(input ck, input rn, output logic [7:0] s); logic [7:0] n; logic [7:0] t [0:1];
  task hit(input logic [7:0] x, input logic k); t[k] <= x; if (x[7]) n <= n + x; endtask
  function logic [7:0] peek(input logic k); return t[k] ^ n; endfunction
  assign s = t[0] + n; endmodule
module K2(input ck, input ck2, input rn, input [7:0] d, output logic [7:0] q); logic [7:0] g1, g2; logic [7:0] n; always_ff @(posedge ck or negedge rn) if (!rn) n <= 0; else n <= n + d; always_ff @(posedge ck2 or negedge rn) if (!rn) {q, g2, g1} <= 0; else {q, g2, g1} <= {g2, g1, n ^ (n >> 1)}; endmodule
module case_1613000070(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [47:0] o, output [2:0] p); wire rst_n = ~rst;
logic pt0; logic [2:0] ps0; logic [7:0] ph0, pq0; wire pv0 = a[3]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {pt0, ph0} <= 0; else if (pv0) begin pt0 <= ~pt0; ph0 <= (a ^ b); end always_ff @(posedge clk or negedge rst_n) if (!rst_n) ps0 <= 0; else ps0 <= {ps0[1:0], pt0}; wire pe0 = ps0[2] ^ ps0[1]; always_ff @(posedge clk) if (pe0) pq0 <= ph0;
wire [7:0] w0_ = pq0;
wire k1; K1 #(3) k1_i(.ck(clk), .an(rst_n), .rn(k1));
wire [7:0] mc1; Mc1 mi1(.ck(clk), .rn(rst_n), .s(mc1)); always @(posedge clk) begin if (f) mi1.hit(w0_, (k1 ^ b[7])); if ((f & w0_[0])) mi1.hit(a, w0_[6]); end
wire [7:0] w1_ = (mc1 + mi1.n);
wire [7:0] k2; K2 k2_i(clk, clk, rst_n, a, k2);
logic [1:0] op2, on2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) op2 <= 0; else op2 <= op2 == 2 ? 0 : op2 + 1; always_ff @(negedge clk or negedge rst_n) if (!rst_n) on2 <= 0; else on2 <= op2; wire oc2 = (op2 == 2) | (on2 == 2); logic [7:0] oq2; always_ff @(posedge oc2) oq2 <= oq2 + (k2 & k2);
wire [7:0] w2_ = oq2;
logic [7:0] q3; always_ff @(posedge clk) if ((f ^ w1_[0])) q3 <= a;
logic [7:0] q4; always_ff @(posedge clk or negedge k1 or negedge rst_n) if (!k1) q4 <= 8'd242; else if (!rst_n) q4 <= 8'd175; else q4 <= (q4 & k2);
assign o = {w0_, w1_, k2, w2_, q3, q4}; assign p = {1'b0, pe0, k1};
endmodule
