//C clk=4@0,ck=6@1

module case_404560725(input clk, input ck, input f, input [3:0] a, output [3:0] o);
wire [2:0] w1; assign w1 = {a[0], (ck ^ f), a[1]};
logic w2; always_comb begin w2 = 0; if (ck) w2 = 1; else w2 = 0; end
logic k3; always_ff @(posedge ck) k3 <= k3;
logic [3:0] q4; always_latch if (ck & (ck ? w2 : w2)) q4 = a;
function automatic logic w6f(input logic x); return x | !f & x; endfunction wire w6 = w6f(((clk + f + f) >> 1 != 0));
logic [3:0] q5; always @(w6) q5 = q5 + 1;
wire [2:0] w8; assign w8 = {k3, (ck ? f : f), w1[1]};
logic w9; always_comb begin w9 = 1; if (({clk, (ck ? a[1] : a[1])} == 2'b11)) w9 = 1; else w9 = 0; end
logic [3:0] q7; always_ff @(posedge w8[1] or posedge w9) if (w9 == 1) q7 <= a; else q7 <= q4;
assign o = {q5};
endmodule
