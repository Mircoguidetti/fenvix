//C clk=2
package g_typ_730000452_p; typedef enum logic [3:0] {E2=4'd4,E3=4'd14,E4=4'd9,E5=4'd11,E6=4'd10} en_t1;
 typedef struct packed { logic [0:3] f0; en_t1 [0:1] f1; logic signed [19:3] f2; en_t1  f3; } st_t7;
 typedef enum logic [1:0] {E10=2'd3,E11=2'd1,E12=2'd2,E13=2'd0} en_t9;
 typedef enum logic [3:0] {E22=4'd11,E23=4'd14} en_t21;
 typedef enum logic [1:0] {E25=2'd0,E26=2'd2} en_t24;
 typedef enum logic [3:0] {E28=4'd10,E29=4'd15,E30=4'd2,E31=4'd5} en_t27;
 typedef struct packed { en_t21  f0; en_t24  f1; logic [17:-2] f2; en_t27  f3; } st_t32; endpackage
import g_typ_730000452_p::*;
module g_typ_730000452_s #(parameter W = 4, parameter int K = W*2-1)(input clk, input signed [W-1:0] i, input [K:0] j, output logic [W:0] o, output p); logic signed [K:0] t; always_ff @(posedge clk) begin t <= t + i; o <= t[K -: W] ^ j; end assign p = ^t; endmodule
module g_typ_730000452(input clk, input logic [7:0] a, input logic signed [7:0] b, input logic [15:0] c, input logic [39:0] e, input st_t7  pi, output logic [10:0][63:0] o, output logic [63:0] h);
 function automatic logic [7:0] f17(input logic signed [8:0] x, input logic [5:0] y = 6'd61); f17 = ((x | x) & {1{4'(y)}}); f17[2:0] = (x ^ ({2{4'(x)}} ~^ (y * x))); return f17 ^ (x ^ '1); endfunction
 function automatic logic signed [4:0] f18(input logic signed [8:0] x, input logic [5:0] y = 6'd57); f18 = y; for (int i19 = 0; i19 < 3; i19++) begin if (x[7]) break; begin for (int i20 = 0; i20 < 5; i20++) begin begin f18 = (x ^ ((|x[8:2]) ? (x * y) : (31'(x) inside {3, [3:17]}))); if (({4'(((x >> x[2:0]) >>> x[1:0]))} ==? 4'b1?10)) begin f18 = ((^x) + $unsigned(y)); end end end f18[4:3] = $unsigned(y); end end return f18 ^ (7 ^ 32'd1); endfunction
 st_t32 [1:0] w33;
 always_comb begin w33 = ((a > c[13:7]) && (^4'(q16))); for (int i34 = 0; i34 < 5; i34++) begin begin for (int i35 = 0; i35 < 4; i35++) begin begin priority case (c[1:0]) 2'b00, 2'b00: begin w33[(0+32'(b[0:0]))].f3 = en_t27'(((~|(b) <= (b[(0+32'(b[2:0]))] << a[1:0])) ? ((q15[(0+32'(b[1:0]))] | q15[(0+32'(a[1:0]))]) - (q16 | a)) : c[(0+32'(b[3:0]))])); w33[(0+32'(c[0:0]))] = e; end 2'b00: begin w33 = (7 ~^ f18(e, .y(-1))); w33[0].f2 = 31'd3; end endcase end end if (b[0]) begin w33 = {3{16'(q15[1])}}; end else begin w33[1].f0 = en_t21'((((q14[(0+32'(b[0:0]))] > c[1]) || (7 != q15[(0+32'(c[1:0]))])) ? '1 : -1)); end end end w33 = c; if (b[0]) begin w33 = ((-(q16) | (|q15[(0+32'(a[1:0]))])) ^ 64'(((a != e) ? q14[1] : q16[2 +: 3]))); end end
 logic [19:0] w37;
 always_comb begin w37 = $unsigned(q8.f0); w37 |= 3; w37 = (((b[7] <<< a[0:0]) + 1) & ^((q15[(0+32'(b[1:0]))] << a[3:0]))); end
 st_t7  q8;
 en_t9 [1:0] q14;
 en_t9  q15[3:0];
 logic [8:0] q16;
 always_ff @(posedge clk) begin q16 <= w33; end
 always_ff @(posedge clk) begin for (int i39 = 0; i39 < 4; i39++) begin begin if ((|q8.f0[1 +: 1])) begin q14[0] <= en_t9'((((q15[1] <<< b[1:0]) != (&b)) ? ($signed(q14[(0+32'(c[0:0]))]) ^ pi) : e)); end case (a[1:0]) 2'b11, 2'b10: begin q14[(0+i39%2)] <= en_t9'((((b == e[(0+32'(a[4:0]))]) ? (({6'(pi)} !=? 6'b??1??0) ? b : q14[0]) : {1{w37}}) << b[3:0])); end 2'b11, 2'b00: begin q15[3] <= en_t9'(((&q16) ? ($signed(9'(q15[3])) <<< b[3:0]) : $signed(q14))); q14[(0+32'(c[0:0]))] <= en_t9'(c[(0+32'(c[0:0])) +: 15]); end 2'b01, 2'b01: begin q15[(0+i39%4)] <= en_t9'((((e * w33[(0+i39%2)].f0) + {9'(a[1:1]), pi.f0[3]}) & (q8.f3 ^ q15[(0+32'(c[1:0]))]))); end default: begin q14[(0+32'(c[0:0]))] <= en_t9'({q15[1], b}); for (int i40 = 0; i40 < 2; i40++) begin begin q15[(0+32'(c[1:0]))] <= en_t9'($countones(16'({3{1'(pi.f1[(0+32'(a[0:0]))])}}))); end end end endcase end end q15[3] <= en_t9'(q8.f1[(0+32'(b[0:0]))]); repeat (3) begin repeat (3) begin for (int i43 = 0; i43 < 5; i43++) begin begin q15[2] <= en_t9'(a); end end casez (b[1:0]) 2'b01, 2'b?0: begin q14[(0+32'(b[0:0]))] <= en_t9'({2{q16}}); end 2'b00: begin q14[(0+32'(b[0:0]))] <= en_t9'(w33[1].f2); q14[(0+32'(b[0:0]))] <= en_t9'(-((a[4] ? (a & q16) : (q15[(0+32'(b[1:0]))] | 3'sb101)))); end endcase end end if ((q8.f2 inside {24, [2:21]})) begin if (a[4]) begin q15[(0+32'(a[1:0]))] <= en_t9'(($unsigned(b) ^ (&(7) + (c[1] ~^ e)))); end else begin q14[1] <= en_t9'(((({6'(23'd0)} !=? 6'b?1?1?0) ? w37 : (e[(0+32'(b[4:0]))+0 -: 1] ~^ w37[(0+32'(a[2:0])) +: 7])) ^ (b | (b[6:4] * '1)))); if (b[0]) begin q14[(0+32'(c[0:0]))] <= en_t9'({a, 16'('1)}); end else begin q14 <= pi.f0; end end end else begin q14[(0+32'(a[0:0]))] <= en_t9'((b & ((q14[(0+32'(c[0:0]))] | -1) & a))); end end
 logic [6:0] z1; logic [3:0] z2; g_typ_730000452_s #(.W(12)) u(.clk(clk), .i({q16[3:2], q8.f2}), .j(e), .o({z2[1], z1}), .p());
 assign o[0] = 64'(z1);
 assign o[1] = 64'(z2);
 assign o[2] = 64'(w33);
 assign o[3] = 64'(w37);
 assign o[4] = 64'(q8);
 assign o[5] = 64'(q14);
 assign o[6] = 64'(q15[0]);
 assign o[7] = 64'(q15[1]);
 assign o[8] = 64'(q15[2]);
 assign o[9] = 64'(q15[3]);
 assign o[10] = 64'(q16);
 assign h = 64'(z1) ^ 64'(z2) ^ 64'(w33) ^ 64'(w37) ^ 64'(q8) ^ 64'(q14) ^ 64'(q15[0]) ^ 64'(q15[1]) ^ 64'(q15[2]) ^ 64'(q15[3]) ^ 64'(q16);
endmodule
