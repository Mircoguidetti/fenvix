//C clk=2,clk2=6@1
module c_520000178(input clk, clk2, rn, s, t, input [4:0] n, input [39:0] a, b, output [39:0] o_v1, output [39:0] o_v2, output [39:0] o_v3, output [39:0] o_v4, output [39:0] o_v5, output [39:0] o_v6, output [39:0] o_u6, output [39:0] o_v7, output [39:0] o_v8);
 function [39:0] f(input [39:0] p, q); integer j; begin f = 0; for (j=0;j<40;j=j+1) f[j] = p[j] ^ q[39-j];  end endfunction
 reg [39:0] tk; task tt(input [39:0] p, output [39:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [39:0] m1 [0:3]; always @(posedge clk) if (((a - {a[0],b[39:1]}) < a)) m1[n[1:0]] <= ((({a[0],b[39:1]} + a) > b) ? ({a[0],b[39:1]} ^ a) : (a - b)); wire [39:0] v1 = m1[a[1:0]];
 reg [39:0] m2 [0:3]; always @(posedge clk2) if (t) m2[n[1:0]] <= ((v1 & v1) + v1); wire [39:0] v2 = m2[a[1:0]];
 wire [39:0] v3; assign v3[19:0] = f(v2, {a[19:0], a[39:20]}); assign v3[39:20] = ((a - v1) >> 1);
 reg [39:0] v4; always @(posedge clk or negedge rn) if (!rn) v4 <= 2; else begin v4 <= f(f(v2, 0), (19 / a)); if (((v2 | v1) != v2)) v4[n] <= ((19 >> n[1:0]) < 0); end
 wire [39:0] v5; assign v5[19:0] = {a[19:0], b[39:20]}; assign v5[39:20] = f((b - b), {a[19:0], a[39:20]});
 reg [39:0] v6, u6; always @(posedge clk) v6 <= (b | (v1 - 0)); always @(posedge clk) u6 <= (b | (v1 - 0));
 wire [39:0] v7; subc_520000178 #(.W(40),.K(3)) i7(.clk(clk2), .d({a[19:0], b[39:20]}), .e(v1[6]), .q(v7));
 wire [39:0] v8; assign v8[19:0] = (~{b[19:0], a[39:20]}); assign v8[39:20] = ((~v3) - (~v5));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000178 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
