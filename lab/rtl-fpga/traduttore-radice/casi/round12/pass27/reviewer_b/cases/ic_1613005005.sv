//C clk=4@0,ck=4@1 rst
module M1 #(parameter A = 3, D = 8)(input wk, rk, input we, re, input [1:0] be, input [A-1:0] wa, ra, input [15:0] wd, output logic [15:0] rd, output [15:0] pk);
  logic [15:0] m [0:D-1]; initial for (int i = 0; i < 8; i++) m[i] = 16'(i * 7567);
  always_ff @(posedge wk) if (we) begin if (be[1]) m[wa][15:8] <= wd[15:8]; if (be[0]) m[wa][7:0] <= wd[7:0]; end
  
  always_latch if (!rk) rd = m[ra]; assign pk = m[2];
endmodule
module K2 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module case_1613005005(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [55:0] o, output [1:0] p); wire rst_n = ~rst;
wire [15:0] m1, m1_p; M1 m1_i(.wk(clk), .rk(clk), .we(en), .re(en), .be({f, (en ^ b[3])}), .wa(a), .ra((a ^ b)), .wd({(a + b), b}), .rd(m1), .pk(m1_p));
wire [7:0] m1_l = m1[7:0], m1_h = m1[15:8], m1_k = m1_p[7:0] ^ m1_p[15:8];
wire [7:0] w0_ = m1_k;
logic [7:0] sr1, so1; logic [2:0] sc1; logic sm1, sk1; wire se1 = en; always_ff @(posedge ck or negedge rst_n) if (!rst_n) begin sk1 <= 0; sc1 <= 0; end else if (se1) begin sk1 <= ~sk1; if (sk1) sc1 <= sc1 + 1; end always_ff @(posedge sk1) sr1 <= {sr1[6:0], sm1}; always_ff @(negedge sk1 or negedge rst_n) if (!rst_n) so1 <= 8'hA5; else so1 <= sc1 == 7 ? (m1_l & m1_l) : so1 << 1; assign sm1 = so1[7];
wire [7:0] w1_ = sr1;
wire k2; K2 #(2) k2_i(.ck(clk), .an(rst_n), .rn(k2));
wire [7:0] w2_ = w1_;
logic [7:0] q3; always_ff @(posedge ck or negedge k2) if (!k2) q3 <= 8'd172; else if ((f & m1_h[1])) q3 <= (m1_k & a);
assign o = {m1_l, m1_h, m1_k, w0_, w1_, w2_, q3}; assign p = {1'b0, k2};
endmodule
