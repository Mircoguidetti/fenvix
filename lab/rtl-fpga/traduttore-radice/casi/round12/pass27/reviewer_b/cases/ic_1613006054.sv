//C clk=4@0,ck=4@1 rst
module In2(input logic kk, input logic [7:0] dd = 8'd51, input logic ee = 1'b1, output logic [7:0] q, z); assign z = dd + 1; always_ff @(posedge kk) if (ee) q <= dd + z; endmodule
module case_1613006054(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [63:0] o, output [2:0] p); wire rst_n = ~rst;
logic [7:0] q1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 8'd18; else q1 <= {q1[0:0], a[7:4]};
wire [7:0] w0_ = q1;
logic [1:0] op1, on1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) op1 <= 0; else op1 <= op1 == 2 ? 0 : op1 + 1; always_ff @(negedge clk or negedge rst_n) if (!rst_n) on1 <= 0; else on1 <= op1; wire oc1 = (op1 == 2) | (on1 == 2); logic [7:0] oq1; always_ff @(posedge oc1) oq1 <= oq1 + q1;
wire [7:0] w1_ = oq1;
wire [7:0] nz2, nq2; if (1) begin : nb2 wire kk = ck; wire [7:0] dd = w1_; wire ee = en; In2 u(.*, .q(nq2), .z(nz2)); end
wire [7:0] w2_ = (nq2 ^ nz2);
logic [7:0] q2; always_ff @(posedge ck or negedge rst_n) if (!rst_n) q2 <= 8'd27; else q2 <= w0_;
logic pt3; logic [2:0] ps3; logic [7:0] ph3, pq3; wire pv3 = q1[5]; always_ff @(posedge oc1 or negedge rst_n) if (!rst_n) {pt3, ph3} <= 0; else if (pv3) begin pt3 <= ~pt3; ph3 <= (q2 - w1_); end always_ff @(posedge clk or negedge rst_n) if (!rst_n) ps3 <= 0; else ps3 <= {ps3[1:0], pt3}; wire pe3 = ps3[2] ^ ps3[1]; always_ff @(posedge clk) if (pe3) pq3 <= ph3;
wire [7:0] w3_ = pq3;
logic pt4; logic [2:0] ps4; logic [7:0] ph4, pq4; wire pv4 = f; always_ff @(posedge oc1 or negedge rst_n) if (!rst_n) {pt4, ph4} <= 0; else if (pv4) begin pt4 <= ~pt4; ph4 <= (a | 8'd6); end always_ff @(posedge oc1 or negedge rst_n) if (!rst_n) ps4 <= 0; else ps4 <= {ps4[1:0], pt4}; wire pe4 = ps4[2] ^ ps4[1]; always_ff @(posedge oc1) if (pe4) pq4 <= ph4;
wire [7:0] w4_ = pq4;
logic [7:0] q3; always_ff @(negedge oc1 or negedge rst_n) if (!rst_n) q3 <= 8'd210; else q3 <= (q3 | 8'd57);
assign o = {q1, w0_, w1_, w2_, q2, w3_, w4_, q3}; assign p = {1'b0, pe3, pe4};
endmodule
