//C clk=4@0 rst_n
module Ll1 #(parameter W = 8, parameter type T = logic [W-1:0])(input g, input T d, output T q, output T nq); always_latch if (g) q <= d; assign nq = ~q; endmodule
module case_1612000047(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [47:0] o, output [0:0] p);
logic [7:0] la0 [0:3]; logic [1:0] lw0; logic [7:0] ld0; logic le0; always_ff @(posedge clk) begin lw0 <= 2'((b - a)); ld0 <= a; le0 <= b[1]; end for (genvar g = 0; g < 4; g++) begin : lg0 wire ws = le0 & (lw0 == g) & ~clk; always_latch if (ws) la0[g] <= ld0; end
wire [7:0] w0_ = (la0[2'((b & a))] ^ la0[2]);
logic [1:0] op1, on1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) op1 <= 0; else op1 <= op1 == 2 ? 0 : op1 + 1; always_ff @(negedge clk or negedge rst_n) if (!rst_n) on1 <= 0; else on1 <= op1; wire oc1 = (op1 == 2) | (on1 == 2); logic [7:0] oq1; always_ff @(posedge oc1) oq1 <= oq1 + (a | w0_);
wire [7:0] w1_ = oq1;
wire [7:0] l1a, l1b; Ll1 #(.T(logic [7:0])) l1_i(~clk, w1_, l1a, l1b);
logic [7:0] sr2, so2; logic [2:0] sc2; logic sm2, sk2; wire se2 = !f; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sk2 <= 0; sc2 <= 0; end else if (se2) begin sk2 <= ~sk2; if (sk2) sc2 <= sc2 + 1; end always_ff @(posedge sk2) sr2 <= {sr2[6:0], sm2}; always_ff @(negedge sk2 or negedge rst_n) if (!rst_n) so2 <= 8'hA5; else so2 <= sc2 == 7 ? a : so2 << 1; assign sm2 = so2[7];
wire [7:0] w2_ = sr2;
logic [7:0] q2; always_ff @(negedge clk or negedge rst_n) if (!rst_n) q2 <= 8'd75; else q2 <= b;
assign o = {w0_, w1_, l1a, l1b, w2_, q2}; assign p = {1'b0};
endmodule
