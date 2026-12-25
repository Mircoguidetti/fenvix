//C clk=2,clk2=6@1
module c_530000019(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_u1, output [15:0] o_v2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] ^ q[15-j]; f = f ^ (p >> 1); end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 3; if (p[1]) o = o + 1; end endtask
 reg [15:0] v1, u1; always @(posedge clk2) begin u1 = ({b[7:0], a[15:8]} | (a >> n[1:0]));  v1 <= u1 + v1; end
 reg [15:0] v2, u2; always @(posedge clk) begin u2 = ((((~a) != u1) ? u1 : b) + (a >> 1)); if (((v1 >> n) != u1)) u2 = u2 + {b[7:0], a[15:8]}; v2 <= u2 + v2; end
 wire [15:0] v3; assign v3[7:0] = (((14 & v1) != v2) ? {b[7:0], b[15:8]} : ({a[0],b[15:1]} + v1)); assign v3[15:8] = ({a[0],b[15:1]} & (b[1] ? u1 : 19));
 wire [15:0] v4; assign v4[7:0] = (((({a[0],b[15:1]} | v1) == v2) ? v2 : b) - v2); assign v4[15:8] = {b[7:0], b[15:8]};
 wire [15:0] v5; subc_530000019 #(.W(16),.K(1)) i5(.clk(clk2), .d((v2 | v2)), .e(v2[9]), .q(v5));
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
endmodule
module subc_530000019 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
