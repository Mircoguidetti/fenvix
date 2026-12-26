//C clk=4@0,ck=4@1 rst
module Mc0(input ck, input rn, output logic [7:0] s); logic [7:0] n; logic [7:0] t [0:1];
  task hit(input logic [7:0] x, input logic k); t[k] <= x; if (x[7]) n <= n + x; endtask
  function logic [7:0] peek(input logic k); return t[k] ^ n; endfunction
  always_ff @(posedge ck) s <= peek(n[0]); endmodule
module In3(input logic kk, input logic [7:0] dd = 8'd168, input logic ee = 1'b1, output logic [7:0] q, z); assign z = dd + 1; always_ff @(posedge kk) if (ee) q <= dd + z; endmodule
module case_1612000172(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [39:0] o, output [0:0] p); wire rst_n = ~rst;
wire [7:0] mc0; Mc0 mi0(.ck(ck), .rn(rst_n), .s(mc0)); always @(posedge clk) begin if (en) mi0.hit((b | a), en); if (b[5]) mi0.hit(b, en); end
logic [7:0] mp0; always_ff @(posedge clk) mp0 <= mi0.peek(f);
wire [7:0] w0_ = (mc0 ^ mp0);
logic [3:0] dp1, dn1, dm1; always_ff @(posedge ck or negedge rst_n) if (!rst_n) dp1 <= 0; else {dp1, dm1} <= (a - 8'd113); always_ff @(negedge ck) dn1 <= dm1; wire [3:0] dd1 = ck ? dp1 : dn1;
logic [3:0] ds1; always_ff @(posedge ck) ds1 <= dd1;
wire [7:0] w1_ = {dd1, ds1};
logic [3:0] dp2, dn2, dm2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dp2 <= 0; else {dp2, dm2} <= b; always_ff @(negedge clk) dn2 <= dm2; wire [3:0] dd2 = clk ? dp2 : dn2;
logic [3:0] ds2; always_ff @(negedge clk) ds2 <= dd2;
wire [7:0] w2_ = {dd2, ds2};
wire [7:0] nz3, nq3; if (1) begin : nb3 wire kk = clk; wire [7:0] dd = (a & 8'd195); wire ee = (f & a[3]); In3 u(.*, .q(nq3), .z(nz3)); end
wire [7:0] w3_ = (nq3 ^ nz3);
logic [7:0] q1; always_ff @(posedge clk) if (en) q1 <= w3_;
assign o = {w0_, w1_, w2_, w3_, q1}; assign p = {1'b0};
endmodule
