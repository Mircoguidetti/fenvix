module s #(parameter A = 0)(output int bits, output int sg, output logic [39:0] cat, output logic [63:0] sh, output lt);
 assign bits = $bits(A); assign sg = (A - A - 1) < 0; assign cat = {1'b1, A}; assign sh = ~A; assign lt = (A - 4'd5) < 0; endmodule
module pa(output int b [0:12], output int g[0:12], output logic [39:0] c[0:12], output logic [63:0] h[0:12]);
 localparam P = 4'd3; localparam signed [5:0] Q = -3; localparam [7:0] R = 8'h81; parameter logic [2:0] S = 3; typedef enum logic [1:0] {X,Y} e_t; localparam e_t T = Y;
 s #(P) u0(b[0], g[0], c[0], h[0],); s #(P+1) u1(b[1], g[1], c[1], h[1],); s #(Q) u2(b[2], g[2], c[2], h[2],); s #(R) u3(b[3], g[3], c[3], h[3],);
 s #(S) u4(b[4], g[4], c[4], h[4],); s #(T) u5(b[5], g[5], c[5], h[5],); s #(Y) u6(b[6], g[6], c[6], h[6],); s #({P,P}) u7(b[7], g[7], c[7], h[7],);
 s #(R[3:0]) u8(b[8], g[8], c[8], h[8],); s #(-P) u9(b[9], g[9], c[9], h[9],); s #(4'd9) u10(b[10], g[10], c[10], h[10],); s #(P==3) u11(b[11], g[11], c[11], h[11],); s #($unsigned(5)) u12(b[12], g[12], c[12], h[12],);
endmodule
