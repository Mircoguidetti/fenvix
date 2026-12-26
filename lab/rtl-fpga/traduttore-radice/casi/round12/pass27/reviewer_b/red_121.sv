module K1 #(parameter N = 3)(input ck, input rn, output logic g); logic [1:0] n; always_ff @(posedge ck or negedge rn) if (!rn) begin n <= 0; g <= 0; end else if (n == N - 1) begin n <= 0; g <= ~g; end else n <= n + 1; endmodule
module In2(input logic kk, input logic [7:0] dd = 8'd75, input logic ee = 1'b1, output logic [7:0] q, z); assign z = dd + 1; always_ff @(posedge kk) if (ee) q <= dd + q; endmodule
module case_1612000121(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [31:0] o, output [1:0] p); wire rst_n = ~rst;
logic [3:0] dp0, dn0, dm0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dp0 <= 0; else {dp0, dm0} <= (a ^ 8'd52); always_ff @(negedge clk) dn0 <= dm0; wire [3:0] dd0 = clk ? dp0 : dn0;
logic [3:0] ds0; always_ff @(posedge clk) ds0 <= dd0;
wire [7:0] w0_ = {dd0, ds0};
wire k1; K1 #(3) k1_i(.ck(ck), .rn(rst_n), .g(k1));
wire [7:0] nz2, nq2; if (1) begin : nb2 wire kk = clk; wire [7:0] dd = (w0_ + w0_); wire ee = f; In2 u(.*, .q(nq2), .z(nz2)); end
wire [7:0] w2_ = (nq2 ^ nz2);
assign o = {w2_}; assign p = {1'b0, k1};
endmodule
