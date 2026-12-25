//C clk=2
package g_typ_730000206_p; typedef enum logic [2:0] {E2=3'd5,E3=3'd7,E4=3'd4,E5=3'd0,E6=3'd1} en_t1;
 typedef enum logic [1:0] {E8=2'd3,E9=2'd1} en_t7;
 typedef struct packed { en_t1  f0; en_t7  f1; } st_t10;
 typedef enum logic [3:0] {E12=4'd11,E13=4'd13,E14=4'd2,E15=4'd5,E16=4'd9,E17=4'd6} en_t11;
 typedef struct packed { st_t10  f0; en_t7  f1; en_t11 [3:0] f2; st_t10  f3; } st_t18;
 typedef enum logic [2:0] {E21=3'd5,E22=3'd7,E23=3'd3,E24=3'd6,E25=3'd0} en_t20;
 typedef enum logic [2:0] {E27=3'd1,E28=3'd2,E29=3'd7,E30=3'd4,E31=3'd6} en_t26;
 typedef struct packed { logic [0:7] f0; en_t20  f1; en_t26  f2; st_t10  f3; } st_t32;
 typedef enum logic [2:0] {E34=3'd0,E35=3'd7} en_t33;
 typedef union packed { en_t33  a; logic [2:0] b; } un_t36;
 typedef struct packed { st_t32  f0; un_t36  f1; st_t18  f2; en_t26  f3; } st_t37;
 typedef enum logic [3:0] {E40=4'd4,E41=4'd2,E42=4'd6,E43=4'd12,E44=4'd1,E45=4'd9} en_t39;
 typedef struct packed { en_t39  f0; un_t36  f1; } st_t46;
 typedef union packed { logic signed [6:-2] a; logic [8:0] b; } un_t49; endpackage
import g_typ_730000206_p::*;
module g_typ_730000206_s #(parameter W = 4, parameter int K = W*2-1)(input clk, input signed [W-1:0] i, input [K:0] j, output logic [W:0] o, output p); logic signed [K:0] t; always_ff @(posedge clk) begin t <= t + i; o <= t[K -: W] ^ j; end assign p = ^t; endmodule
module g_typ_730000206(input clk, input logic [7:0] a, input logic signed [7:0] b, input logic [15:0] c, input logic [39:0] e, input logic [0:0] pi, output logic [10:0][63:0] o, output logic [63:0] h);
 un_t49  w50;
 always_comb begin w50 = un_t49'((((pi + q38[(0+32'(b[0:0]))]) <<< c[1:0]) ^ 33'((c + q19[(0+32'(b[1:0]))]))));  end
 logic [1:7] w51;
 always_comb begin w51 = q38[(0+32'(b[0:0]))].f0.f3.f0; if (c[0]) begin if (($signed(q47[3]) == ((e[9+26 -: 27] ^ q47[(3+32'(a[0:0]))].f1.b) & (e ^ q48[3].a)))) begin for (int i52 = 0; i52 < 5; i52++) begin if (((q38[(0+32'(a[0:0]))].f2.f2[(0+32'(a[1:0]))] <= (q19[(0+32'(c[1:0]))].f3 - c)) && (q38[0].f1 <= ((&q19[2].f1) ? b[1 +: 2] : pi)))) break; begin w51[2:7] = (w50.a[5:1] << a[2:0]); w51[1:5] = ({34'(a[2+5 -: 6]), b} | ((e & b) ^ $unsigned(c))); end end w51[3:7] = 64'(((q48[(3+32'(a[0:0]))].a ^ q47) & e)); end end else begin case (b[1:0]) 2'b00: begin w51[(1+32'(c[1:0]))] = &((q48[(3+32'(b[0:0]))].a ~^ q48[(3+32'(a[0:0]))])); w51 = ((b[0] && b[5]) ? (b | (q48[3] >>> a[0:0])) : (b & (q38[1] >> c[0:0]))); end 2'b11, 2'b01: begin if ((6'(-1) inside {6'b100111})) begin w51[1 +: 4] = $countones(b[0 +: 3]); w51 = w50; end else begin w51[2:5] = c[6]; w51 = e; end for (int i53 = 0; i53 < 3; i53++) begin begin w51 = $countones(a); w51 = {q47, w50.b[(0+i53%9)]}; end end end 2'b01, 2'b00: begin {w51, w51} = (e[22:20] ^ {e[(0+32'(b[4:0]))], w50.a[(-2+32'(c[2:0]))]}); w51[1+1 -: 2] = c[3]; end 2'b00, 2'b10: begin w51 = pi; w51[(1+32'(c[0:0]))+5 -: 6] = b; end 2'b11, 2'b10: begin w51 = pi; end default: begin w51[6:7] = {e[34], 34'((7 ^ a[(0+32'(c[1:0])) +: 5]))}; end endcase end end
 st_t18  q19[3:0];
 st_t37  q38[1:0];
 st_t46 [4:3] q47;
 un_t36  q48[4:3];
 always_ff @(negedge clk) begin q19[2].f3.f0 <= en_t1'(c); q19[(0+32'(a[1:0]))] <= (e[(0+32'(c[4:0]))] | ((w51[2] + pi) << a[3:0])); end
 always_ff @(posedge clk) begin if ((&q48[(3+32'(b[0:0]))].a)) begin {q48[(3+32'(a[0:0]))], q48[(3+32'(b[0:0]))].b} <= (33'({9'(q47[3].f1), q48[4].a}) <<< a[1:0]); q47[3].f1 <= {a, q47}; end else begin priority case (c[1:0]) 2'b01: begin q47[3].f1.a <= en_t33'(c); q48[(3+32'(a[0:0]))].a <= en_t33'(((b[5] ~^ (q19[2].f0.f1 ~^ q48[4].b)) & q19[2].f2[(0+32'(b[0:0])) +: 2])); end 2'b11, 2'b01: begin if (a[6]) begin q47[(3+32'(c[0:0]))].f1.b <= 3'(((!pi) + a[7])); q48[4].a <= en_t33'($signed(a)); end else begin q47[4].f1 <= (q47[(3+32'(a[0:0]))].f0 | {b, 9'(pi)}); q47[(3+32'(c[0:0]))].f1 <= (q48[(3+32'(b[0:0]))].a << b[0:0]); end end 2'b10: begin q47[(3+32'(a[0:0]))].f0 <= en_t39'({q38[1].f0.f3.f1, q47[(3+32'(b[0:0]))].f0}); end default: begin q47[(3+32'(b[0:0]))] <= (a[7] + (q38[(0+32'(a[0:0]))].f2.f1 * ('1 & q47[(3+32'(b[0:0]))].f1.b[2:1]))); q48[(3+32'(a[0:0]))].a <= en_t33'(($signed(q48[4].a) ~^ ((!c) ? (q48[4].a | q19[(0+32'(c[1:0]))].f3.f0) : (a[4] ? w51 : q47[3].f1.b)))); end endcase end q47[3].f1.b <= pi; q47[(3+32'(a[0:0]))].f0 <= en_t39'(pi); q47 <= $signed(4'(((pi < q38[1].f1) ? b : q47[(3+32'(a[0:0]))]))); end
 assign o[0] = 64'(w50);
 assign o[1] = 64'(w51);
 assign o[2] = 64'(q19[0]);
 assign o[3] = 64'(q19[1]);
 assign o[4] = 64'(q19[2]);
 assign o[5] = 64'(q19[3]);
 assign o[6] = 64'(q38[0]);
 assign o[7] = 64'(q38[1]);
 assign o[8] = 64'(q47);
 assign o[9] = 64'(q48[3]);
 assign o[10] = 64'(q48[4]);
 assign h = 64'(w50) ^ 64'(w51) ^ 64'(q19[0]) ^ 64'(q19[1]) ^ 64'(q19[2]) ^ 64'(q19[3]) ^ 64'(q38[0]) ^ 64'(q38[1]) ^ 64'(q47) ^ 64'(q48[3]) ^ 64'(q48[4]);
endmodule
