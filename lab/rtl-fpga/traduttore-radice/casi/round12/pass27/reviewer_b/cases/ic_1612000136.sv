//C clk=4@0,ck=4@1 rst
module In4(input logic kk, input logic [7:0] dd = 8'd246, input logic ee = 1'b1, output logic [7:0] q, z); assign z = dd + 1; always_ff @(posedge kk) if (ee) q <= dd + q; endmodule
module case_1612000136(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [95:0] o, output [0:0] p); wire rst_n = ~rst;
logic [3:0] dp0, dn0, dm0; always_ff @(posedge ck or negedge rst_n) if (!rst_n) dp0 <= 0; else {dp0, dm0} <= (a ^ 8'd41); always_ff @(negedge ck) dn0 <= dm0; wire [3:0] dd0 = ck ? dp0 : dn0;
logic [3:0] ds0; always_ff @(posedge ck) ds0 <= dd0;
wire [7:0] w0_ = {dd0, ds0};
logic [7:0] l1a, l1b; always_latch if (ck) l1a = w0_; always_latch if (!ck) l1b = l1a + 1;
wire [7:0] w1_ = l1b;
logic [7:0] l2a, l2b; always_latch if (ck) l2a = w1_; always_latch if (!ck) l2b = l2a + 1;
wire [7:0] w2_ = l2b;
logic s03, s13, r03, r13; wire sl3 = (f & w0_[7]); always_ff @(posedge clk or negedge rst_n) if (!rst_n) r03 <= 0; else r03 <= !sl3 & !s13; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s03 <= 0; else s03 <= r03; always_ff @(posedge ck or negedge rst_n) if (!rst_n) r13 <= 0; else r13 <= sl3 & !s03; always_ff @(negedge ck or negedge rst_n) if (!rst_n) s13 <= 0; else s13 <= r13; wire cx3 = (clk & s03) | (ck & s13); logic [7:0] cq3; always_ff @(posedge cx3 or negedge rst_n) if (!rst_n) cq3 <= 0; else cq3 <= cq3 + 1;
wire [7:0] w3_ = cq3;
wire [7:0] nz4, nq4; if (1) begin : nb4 wire kk = clk; wire [7:0] dd = (a + l2b); wire ee = en; In4 u(.*, .q(nq4), .z(nz4)); end
wire [7:0] w4_ = (nq4 ^ nz4);
logic [3:0] dp5, dn5, dm5; always_ff @(posedge ck or negedge rst_n) if (!rst_n) dp5 <= 0; else {dp5, dm5} <= w4_; always_ff @(negedge ck) dn5 <= dm5; wire [3:0] dd5 = ck ? dp5 : dn5;
logic [3:0] ds5; always_ff @(posedge ck) ds5 <= dd5;
wire [7:0] w5_ = {dd5, ds5};
logic [7:0] l3a; always_latch if (!rst_n) l3a = 8'd36; else if (clk) l3a = (b | l1b);
logic [7:0] q4 = 8'd87; always_ff @(posedge clk) q4 <= l1b;
assign o = {w0_, l1a, l1b, w1_, l2a, l2b, w2_, w3_, w4_, w5_, l3a, q4}; assign p = {1'b0};
endmodule
