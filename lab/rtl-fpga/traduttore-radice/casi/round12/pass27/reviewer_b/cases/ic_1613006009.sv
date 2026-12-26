//C clk=4@0,ck=4@1 rst
module Mc0(input ck, input rn, output logic [7:0] s); logic [7:0] n; logic [7:0] t [0:1];
  task hit(input logic [7:0] x, input logic k); t[k] <= x; if (x[7]) n <= n + x; endtask
  function logic [7:0] peek(input logic k); return t[k] ^ n; endfunction
  assign s = t[0] + n; endmodule
module K2 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module case_1613006009(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [39:0] o, output [1:0] p); wire rst_n = ~rst;
wire [7:0] mc0; Mc0 mi0(.ck(clk), .rn(rst_n), .s(mc0)); always @(posedge clk) begin if (f) mi0.hit(a, b[7]); if (!f) mi0.hit((a | 8'd232), b[5]); end
logic [7:0] mp0; always_ff @(negedge clk) mp0 <= mi0.peek(en);
wire [7:0] w0_ = (mc0 ^ mp0);
logic [7:0] q1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 8'd55; else q1 <= (w0_ | a);
logic s01, s11, r01, r11; wire sl1 = en; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r01 <= 0; else r01 <= !sl1 & !s11; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s01 <= 0; else s01 <= r01; always_ff @(posedge ck or negedge rst_n) if (!rst_n) r11 <= 0; else r11 <= sl1 & !s01; always_ff @(negedge ck or negedge rst_n) if (!rst_n) s11 <= 0; else s11 <= r11; wire cx1 = (clk & s01) | (ck & s11); logic [7:0] cq1; always_ff @(posedge cx1 or negedge rst_n) if (!rst_n) cq1 <= 0; else cq1 <= cq1 + 1;
wire [7:0] w1_ = cq1;
wire k2; K2 #(2) k2_i(.ck(cx1), .an(rst_n), .rn(k2));
logic [7:0] la2 [0:3]; logic [1:0] lw2; logic [7:0] ld2; logic le2; always_ff @(posedge cx1) begin lw2 <= 2'(q1); ld2 <= q1; le2 <= (en & q1[7]); end for (genvar g = 0; g < 4; g++) begin : lg2 wire ws = le2 & (lw2 == g) & ~cx1; always_latch if (ws) la2[g] <= ld2; end
wire [7:0] w2_ = (la2[2'(b)] ^ la2[2]);
logic [7:0] q3 = 8'd70; always_ff @(posedge ck or negedge k2 or negedge rst_n) if (!k2) q3 <= 8'd229; else if (!rst_n) q3 <= 8'd86; else q3 <= a;
assign o = {w0_, q1, w1_, w2_, q3}; assign p = {1'b0, k2};
endmodule
