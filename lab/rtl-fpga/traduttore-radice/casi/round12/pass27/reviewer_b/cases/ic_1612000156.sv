//C clk=4@0 rst
module Ll1 #(parameter W = 8, parameter type T = logic [W-1:0])(input g, input T d, output T q, output T nq); always_latch if (g) q <= d; assign nq = ~q; endmodule
module Mc2(input ck, input rn, output logic [7:0] s); logic [7:0] n; logic [7:0] t [0:1];
  task automatic hit(input logic [7:0] x, input logic k); t[k] <= x; if (x[7]) n = n + x; endtask
  function logic [7:0] peek(input logic k); return t[k] ^ n; endfunction
  always_comb s = t[n[0]]; endmodule
module case_1612000156(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [47:0] o, output [0:0] p); wire rst_n = ~rst;
logic s00, s10, r00, r10; wire sl0 = f; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r00 <= 0; else r00 <= !sl0 & !s10; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s00 <= 0; else s00 <= r00; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r10 <= 0; else r10 <= sl0 & !s00; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s10 <= 0; else s10 <= r10; wire cx0 = (clk & s00) | (clk & s10); logic [7:0] cq0; always_ff @(posedge cx0 or negedge rst_n) if (!rst_n) cq0 <= 0; else cq0 <= cq0 + 1;
wire [7:0] w0_ = cq0;
wire [7:0] l1a, l1b; Ll1 #(.T(logic [7:0])) l1_i(clk, (en ? w0_ : a), l1a, l1b);
wire [7:0] w1_ = l1b;
wire [7:0] mc2; Mc2 mi2(.ck(cx0), .rn(rst_n), .s(mc2)); always @(posedge cx0) begin if (l1b[3]) mi2.hit(((f ^ a[3]) ? a : b), f); if (f) mi2.hit(l1a, f); end
wire [7:0] w2_ = (mc2 + mi2.n);
logic [7:0] q2 = 8'd193; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 8'd219; else q2 <= {w1_[3:0], b[7:4]};
assign o = {w0_, l1a, l1b, w1_, w2_, q2}; assign p = {1'b0};
endmodule
