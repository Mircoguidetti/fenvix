//C clk=2,clk2=6@1
module c_520000046(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_v6, output [31:0] o_v7, output [31:0] o_v8, output [31:0] o_v9);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] ^ q[31-j];  end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 3; if (p[1]) o = o + 1; end endtask
 reg [31:0] v1; always_latch if (b[1]) v1 = 5;
 reg [31:0] v2; always @* if (v1[18]) v2 = (b << n[1:0]); else if (v1[18]) v2 = ({a[0],b[31:1]} | {a[0],b[31:1]});
 reg [31:0] v3; always @* if (v1[18]) v3 = f((v2 & v1), b); else if (((b + v1) < {a[0],b[31:1]})) v3 = (a >> 1);
 wire [31:0] v4; assign v4[15:0] = f((v2 << 1), (v1 << n)); assign v4[31:16] = ((~v2) >> 2);
 reg [31:0] v5; always @(posedge clk or negedge rn) if (!rn) v5 <= 8; else begin v5 <= ((11 % b) + f(v4, {a[0],b[31:1]})); if (b[1]) v5[n] <= (v3 < v2); end
 wire [31:0] v6; assign v6[15:0] = (v1 ^ v5); assign v6[31:16] = ((v1[18] ? v2 : v3) - (b / b));
 reg [31:0] v7; always @* begin tt({b[15:0], b[31:16]}, v7); if (((v3 - v2) > a)) tt(v7, v7); end
 reg [31:0] v8; always_latch if (b[1]) v8 = ((v2 << n) | (~v1));
 reg [31:0] v9; always @(posedge clk2 or negedge rn) if (!rn) v9 <= 4; else begin v9 <= (~{b[15:0], b[31:16]}); if (v5[7]) v9[n] <= ({b[15:0], b[31:16]} == v5); end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_v9 = v9;
endmodule
module subc_520000046 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
