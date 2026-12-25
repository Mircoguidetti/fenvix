//C clk=2,clk2=6@1
module c_520000186(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_v6, output [31:0] o_v7);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] & q[31-j];  end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 wire [31:0] v1; assign v1[15:0] = ({a[0],b[31:1]} << n); assign v1[31:16] = ({a[15:0], a[31:16]} & b);
 wire [31:0] v2; assign v2[15:0] = (f(a, b) | (t ? a : v1)); assign v2[31:16] = ((b | v1) | (a[0] ? {a[0],b[31:1]} : {a[0],b[31:1]}));
 wire [31:0] v3; assign v3[15:0] = v2; assign v3[31:16] = f((a + {a[0],b[31:1]}), (a >> n[1:0]));
 reg [31:0] m4 [0:3]; always @(posedge clk) if (t) m4[n[1:0]] <= (f(v3, v3) ^ f(v3, v1)); wire [31:0] v4 = m4[a[1:0]];
 reg [31:0] v5; always @* if (((v2 ^ v1) != {a[0],b[31:1]})) v5 = f({b[15:0], a[31:16]}, v2); else if ((v3 < v2)) v5 = f(b, v4);
 reg [31:0] v6; always @(posedge clk2 or negedge rn) if (!rn) v6 <= 6; else begin v6 <= ((a + 6) ^ (v4 | b)); if (t) v6[n] <= ((v5 & v5) != v1); end
 reg [31:0] v7; always_latch if (v5[1]) v7 = ((v4 | v4) ^ v3);
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
endmodule
module subc_520000186 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
