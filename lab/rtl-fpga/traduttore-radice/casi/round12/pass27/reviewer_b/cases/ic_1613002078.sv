//C clk=4@0 rst
module K1 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module case_1613002078(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [119:0] o, output [2:0] p); wire rst_n = ~rst;
wire k1; K1 #(3) k1_i(.ck(clk), .an(rst_n), .rn(k1));
wire [7:0] w0_ = b;
logic pt1; logic [2:0] ps1; logic [7:0] ph1, pq1; wire pv1 = en; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {pt1, ph1} <= 0; else if (pv1) begin pt1 <= ~pt1; ph1 <= b; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) ps1 <= 0; else ps1 <= {ps1[1:0], pt1}; wire pe1 = ps1[2] ^ ps1[1]; always_ff @(posedge clk) if (pe1) pq1 <= ph1;
wire [7:0] w1_ = pq1;
logic [7:0] q2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 8'd201; else if (pe1) q2 <= q2;
wire [7:0] w2_ = q2;
logic [3:0][7:0] g3_q;
for (genvar g = 0; g < 4; g++) begin : g3 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge clk or negedge k1) if (!k1) g3_q[g] <= 8'(g * 7); else if ((en & q2[7])) g3_q[g] <= (b & 8'd165) + t; end
  else begin : o always_ff @(negedge clk) g3_q[g] <= (b & 8'd165) ^ t; end
  assign t = g3_q[g] >> 1; end
wire [7:0] w3_ = g3[3].t;
logic [7:0] q4 = 8'd107; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q4 <= 8'd75; else q4 <= (w2_ & a);
logic [7:0] sr4, so4; logic [2:0] sc4; logic sm4, sk4; wire se4 = w1_[6]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sk4 <= 0; sc4 <= 0; end else if (se4) begin sk4 <= ~sk4; if (sk4) sc4 <= sc4 + 1; end always_ff @(posedge sk4) sr4 <= {sr4[6:0], sm4}; always_ff @(negedge sk4 or negedge rst_n) if (!rst_n) so4 <= 8'hA5; else so4 <= sc4 == 7 ? (q2 | g3_q[2]) : so4 << 1; assign sm4 = so4[7];
wire [7:0] w4_ = sr4;
logic [1:0] op5, on5; always_ff @(posedge clk or negedge rst_n) if (!rst_n) op5 <= 0; else op5 <= op5 == 2 ? 0 : op5 + 1; always_ff @(negedge clk or negedge rst_n) if (!rst_n) on5 <= 0; else on5 <= op5; wire oc5 = (op5 == 2) | (on5 == 2); logic [7:0] oq5; always_ff @(posedge oc5) oq5 <= oq5 + (k1 ? a : g3_q[0]);
wire [7:0] w5_ = oq5;
logic [7:0] q5 = 8'd28; always_ff @(posedge oc5 or negedge k1) if (!k1) q5 <= 8'd95; else q5 <= g3[3].t;
logic [7:0] q6; always_ff @(posedge clk or negedge k1 or negedge rst_n) if (!k1) q6 <= 8'd183; else if (!rst_n) q6 <= 8'd182; else q6 <= (w4_ + w2_);
assign o = {w0_, w1_, q2, w2_, g3_q[0], g3_q[1], g3_q[2], g3_q[3], g3[3].t, w3_, q4, w4_, w5_, q5, q6}; assign p = {1'b0, k1, pe1};
endmodule
