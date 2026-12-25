//C clk=2
package g_typ_730000102_p; typedef enum logic [1:0] {E2=2'd2,E3=2'd0,E4=2'd1,E5=2'd3} en_t1;
 typedef union packed { en_t1  a; logic [1:0] b; } un_t6;
 typedef union packed { un_t6  a; logic [1:0] b; } un_t7;
 typedef enum logic [3:0] {E9=4'd13,E10=4'd8,E11=4'd12} en_t8;
 typedef struct packed { un_t7  f0; en_t1  f1; } st_t12;
 typedef struct packed { logic [5:1] f0; logic signed [15:0] f1; en_t1  f2; } st_t13;
 typedef struct packed { un_t6  f0; en_t8  f1; st_t12  f2; st_t13  f3; } st_t14; endpackage
import g_typ_730000102_p::*;
module g_typ_730000102_s #(parameter W = 4, parameter int K = W*2-1)(input clk, input signed [W-1:0] i, input [K:0] j, output logic [W:0] o, output p); logic signed [K:0] t; always_ff @(posedge clk) begin t <= t + i; o <= t[K -: W] ^ j; end assign p = ^t; endmodule
module g_typ_730000102(input clk, input logic [7:0] a, input logic signed [7:0] b, input logic [15:0] c, input logic [39:0] e, input un_t7  pi, output logic [5:0][63:0] o, output logic [63:0] h);
 logic signed [3:0][2:0] w17;
 always_comb begin w17 = b; w17 = q15.f0.b; end
 logic [5:3][0:3][1:0] w18;
 always_comb begin w18 = ((e > e) << a[0:0]); {w18, w18} = (((a[3] ? e : w17[0]) - ~(a[7:6])) | e[(0+32'(c[4:0]))]); w18[(3+32'(c[0:0]))] = (((1 - pi) * &(8'sh9c)) - e); end
 st_t14  q15;
 en_t8  q16;
 always_ff @(posedge clk) begin q15.f0.b[0:0] <= (pi.b & q16); end
 logic [6:0] z1; logic [3:0] z2; g_typ_730000102_s #(.W(8)) u(.clk(clk), .i({q15.f3.f0, e}), .j(w18[(3+32'(b[0:0]))]), .o({z2[2], z1[4:0]}), .p());
 assign o[0] = 64'(z1);
 assign o[1] = 64'(z2);
 assign o[2] = 64'(w17);
 assign o[3] = 64'(w18);
 assign o[4] = 64'(q15);
 assign o[5] = 64'(q16);
 assign h = 64'(z1) ^ 64'(z2) ^ 64'(w17) ^ 64'(w18) ^ 64'(q15) ^ 64'(q16);
endmodule
