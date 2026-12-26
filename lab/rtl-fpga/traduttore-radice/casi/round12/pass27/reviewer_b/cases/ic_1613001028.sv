//C clk=4@0,ck=4@1 rst
module Mc0(input ck, input rn, output logic [7:0] s); logic [7:0] n; logic [7:0] t [0:1];
  task automatic hit(input logic [7:0] x, input logic k); t[k] <= x; if (x[7]) n <= n + x; endtask
  function logic [7:0] peek(input logic k); return t[k] ^ n; endfunction
  always_ff @(posedge ck) s <= peek(n[0]); endmodule
module K1 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module case_1613001028(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [39:0] o, output [1:0] p); wire rst_n = ~rst;
wire [7:0] mc0; Mc0 mi0(.ck(ck), .rn(rst_n), .s(mc0)); always @(negedge ck) begin if (f) mi0.hit({a[0:0], b[7:4]}, !en); if (!en) mi0.hit((a & b), f); end
wire [7:0] w0_ = (mc0 + mi0.n);
logic [7:0] la1 [0:3]; logic [1:0] lw1; logic [7:0] ld1; logic le1; always_ff @(posedge clk) begin lw1 <= 2'(b); ld1 <= a; le1 <= b[1]; end for (genvar g = 0; g < 4; g++) begin : lg1 wire ws = le1 & (lw1 == g) & ~clk; always_latch if (ws) la1[g] <= ld1; end
wire [7:0] w1_ = (la1[2'(w0_)] ^ la1[2]);
wire k1; K1 #(2) k1_i(.ck(clk), .an(rst_n), .rn(k1));
logic [1:0] op2, on2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) op2 <= 0; else op2 <= op2 == 2 ? 0 : op2 + 1; always_ff @(negedge clk or negedge rst_n) if (!rst_n) on2 <= 0; else on2 <= op2; wire oc2 = (op2 == 2) | (on2 == 2); logic [7:0] oq2; always_ff @(posedge oc2) oq2 <= oq2 + (a[0] ? w1_ : b);
wire [7:0] w2_ = oq2;
logic [7:0] q2; always_ff @(posedge ck or negedge rst_n) if (!rst_n) q2 <= 8'd26; else if (k1) q2 <= b;
logic [7:0] q3 = 8'd198; always_ff @(negedge clk or negedge k1) if (!k1) q3 <= 8'd5; else if (w0_[2]) q3 <= q3;
assign o = {w0_, w1_, w2_, q2, q3}; assign p = {1'b0, k1};
endmodule
