//C clk=4@0,ck=4@1 rst
module K1 #(parameter N = 3)(input ck, input rn, output logic g); logic [1:0] n; always_ff @(posedge ck or negedge rn) if (!rn) begin n <= 0; g <= 0; end else if (n == N - 1) begin n <= 0; g <= ~g; end else n <= n + 1; endmodule
module In2(input logic kk, input logic [7:0] dd = 8'd75, input logic ee = 1'b1, output logic [7:0] q, z); assign z = dd + 1; always_ff @(posedge kk) if (ee) q <= dd + q; endmodule
module case_1612000121(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [31:0] o, output [1:0] p); wire rst_n = ~rst;
logic [3:0] dp0, dn0, dm0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dp0 <= 0; else {dp0, dm0} <= (a ^ 8'd52); always_ff @(negedge clk) dn0 <= dm0; wire [3:0] dd0 = clk ? dp0 : dn0;
logic [3:0] ds0; always_ff @(posedge clk) ds0 <= dd0;
wire [7:0] w0_ = {dd0, ds0};
logic [3:0] dp1, dn1, dm1; always_ff @(posedge ck or negedge rst_n) if (!rst_n) dp1 <= 0; else {dp1, dm1} <= {b[1:0], b[7:4]}; always_ff @(negedge ck) dn1 <= dm1; wire [3:0] dd1 = ck ? dp1 : dn1;
logic [3:0] ds1; always_ff @(posedge clk) ds1 <= dd1;
wire [7:0] w1_ = {dd1, ds1};
wire k1; K1 #(3) k1_i(.ck(ck), .rn(rst_n), .g(k1));
wire [7:0] nz2, nq2; if (1) begin : nb2 wire kk = clk; wire [7:0] dd = (w0_ + w0_); wire ee = f; In2 u(.*, .q(nq2), .z(nz2)); end
wire [7:0] w2_ = (nq2 ^ nz2);
logic [7:0] q2 = 8'd52; always_ff @(posedge ck) q2 <= (w1_ - a);
assign o = {w0_, w1_, w2_, q2}; assign p = {1'b0, k1};
endmodule
