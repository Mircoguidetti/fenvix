//C clk=4@0 rst
module K2 #(parameter N = 3)(input ck, input rn, output logic g); logic [1:0] n; always_ff @(posedge ck or negedge rn) if (!rn) begin n <= 0; g <= 0; end else if (n == N - 1) begin n <= 0; g <= ~g; end else n <= n + 1; endmodule
module In1(input logic kk, input logic [7:0] dd = 8'd183, input logic ee = 1'b1, output logic [7:0] q, z); assign z = dd + 1; always_ff @(posedge kk) if (ee) q <= dd + q; endmodule
module K3 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module case_1612000194(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [47:0] o, output [2:0] p); wire rst_n = ~rst;
logic [7:0] l1a, l1b; always_latch if (clk) l1a = (b - b); always_latch if (!clk) l1b = l1a + 1;
wire [7:0] w0_ = l1b;
wire k2; K2 #(2) k2_i(.ck(clk), .rn(rst_n), .g(k2));
wire [7:0] nz1, nq1; if (1) begin : nb1 wire kk = clk; wire [7:0] dd = (b & w0_); wire ee = (f & a[0]); In1 u(.kk, .dd, .q(nq1), .z(nz1)); end
wire [7:0] w1_ = (nq1 ^ nz1);
wire k3; K3 #(3) k3_i(.ck(k2), .an(rst_n), .rn(k3));
wire [7:0] w2_ = w1_;
logic [7:0] q4 = 8'd126; always_ff @(negedge k2 or negedge k3) if (!k3) q4 <= 8'd103; else if (a[3]) q4 <= (w2_ | a);
assign o = {l1a, l1b, w0_, w1_, w2_, q4}; assign p = {1'b0, k2, k3};
endmodule
