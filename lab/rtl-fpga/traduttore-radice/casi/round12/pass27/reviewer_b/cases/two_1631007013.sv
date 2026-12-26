//C clk=2@0,ck=6@1 rst_n

module case_1631007013(input clk, input ck, input rst_n, input en, input f, input [16:0] a, input [16:0] b, output [67:0] o, output [0:0] p);
logic [1:0] op0, on0; always_ff @(posedge ck or negedge rst_n) if (!rst_n) op0 <= 0; else op0 <= op0 == 2 ? 0 : op0 + 1; always_ff @(negedge ck or negedge rst_n) if (!rst_n) on0 <= 0; else on0 <= op0; wire oc0 = (op0 == 2) | (on0 == 2); logic [16:0] oq0; always_ff @(posedge oc0) oq0 <= oq0 + b;
wire [16:0] w0_ = oq0;
struct packed {logic c; logic r; logic [5:0] x;} k1; assign k1.c = ~clk; assign k1.r = rst_n; assign k1.x = 6'({b[0:0], b[7:4]});
logic [16:0] u21; wire us1 = f; always @(posedge ck or posedge us1 or negedge rst_n) if (us1) u21 <= a; else if (!rst_n) u21 <= 17'd148; else u21 <= (b & 17'd116);
wire [16:0] w1_ = u21;
logic [16:0] n2, t2; logic [16:0] m2 [0:3]; logic [1:0] p2; logic [16:0] g2 [0:1][0:1]; always @(negedge clk) begin begin : lp for (int j = 0; j < 8; j++) begin automatic logic [16:0] z = t2; if (z[j]) begin n2 <= 17'(j); disable lp; end z++; t2 = z; end end end
wire [16:0] w2_ = (n2 + t2);
logic [16:0] q2 = 17'd0; always_ff @(posedge k1.c or negedge k1.r) if (!k1.r) q2 <= 17'd115; else if (w1_[16]) q2 <= {w2_[0:0], b[7:4]};
assign o = {w0_, w1_, w2_, q2}; assign p = {1'b0};
endmodule
