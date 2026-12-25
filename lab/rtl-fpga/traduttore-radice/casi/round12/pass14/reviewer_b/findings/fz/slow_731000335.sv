//C clk=2
package g_typ_731000335_p; typedef enum logic [2:0] {E2=3'd1,E3=3'd0,E4=3'd2} en_t1;
 typedef enum logic [3:0] {E7=4'd3,E8=4'd1,E9=4'd6} en_t6;
 typedef struct packed { en_t6 [1:0] f0; en_t1  f1; } st_t10;
 typedef enum logic [3:0] {E14=4'd14,E15=4'd0} en_t13;
 typedef enum logic [3:0] {E17=4'd7,E18=4'd9,E19=4'd2} en_t16;
 typedef struct packed { en_t13  f0; en_t16  f1; st_t10  f2; } st_t20;
 typedef union packed { st_t20  a; logic [18:0] b; } un_t21;
 typedef union packed { logic signed [1:0] a; logic [1:0] b; } un_t29;
 typedef enum logic [1:0] {E33=2'd2,E34=2'd0,E35=2'd3} en_t32;
 typedef struct packed { en_t32  f0; un_t21  f1; en_t13  f2; } st_t36;
 typedef enum logic [3:0] {E38=4'd1,E39=4'd12,E40=4'd9,E41=4'd11} en_t37;
 typedef struct packed { logic [1:0][3:0] f0; st_t36  f1; logic [0:0] f2; en_t37  f3; } st_t42;
 typedef enum logic [2:0] {E48=3'd6,E49=3'd1,E50=3'd5,E51=3'd4} en_t47;
 typedef struct packed { en_t13  f0; en_t47 [1:-2] f1; en_t47  f2; } st_t52; endpackage
import g_typ_731000335_p::*;
module g_typ_731000335_s #(parameter W = 4, parameter int K = W*2-1)(input clk, input signed [W-1:0] i, input [K:0] j, output logic [W:0] o, output p); logic signed [K:0] t; always_ff @(posedge clk) begin t <= t + i; o <= t[K -: W] ^ j; end assign p = ^t; endmodule
module g_typ_731000335(input clk, input logic [7:0] a, input logic signed [7:0] b, input logic [15:0] c, input logic [39:0] e, input logic [0:0] pi, output logic [10:0][63:0] o, output logic [63:0] h);
 function automatic logic signed [4:0] f23(input logic signed [8:0] x, input logic [5:0] y = 6'd11); f23 = ({y, x[0]} | (x - y)); repeat (2) begin f23 = x; case (1'b1) x[0]: begin priority case (x[1:0]) 2'b11, 2'b01: begin f23[(0+32'(x[0:0])) +: 3] = ((&x[4:4]) & (x <<< x[1:0])); f23 = {3{16'({2{y[1]}})}}; end 2'b01: begin f23 = {31'((x[3 +: 2] ^ 8'sh9c)), x}; f23[2 +: 2] = ((7 ^ '1) ~^ ((y <= x) ? ((^y[0 +: 1]) ? y[5:4] : y) : y)); end 2'b10, 2'b00: begin f23 = (31'(x[(0+32'(x[2:0]))]) inside {26, [2:16]}); end 2'b10, 2'b00: begin f23 = {x[7:2], y}; end 2'b00, 2'b11: begin f23 = (&9'(x)); end default: begin f23 = $unsigned(4'(64'(x))); f23 = x; end endcase f23 = ((y[3] << x[0:0]) >= y); end (^y): begin f23[0:0] = ($unsigned(y) >> x[2:0]); end (((|x[2]) ? x[2] : y) > ((x inside {5, [3:12]}) ? 8'sh9c : (y << x[2:0]))): begin priority case (x[2:0]) 3'b001: begin f23 = (((y[(0+32'(x[1:0]))] * x[5]) != (x[7] ? x : -1)) ? 16'((7 ^ x)) : (x <<< x[0:0])); end 3'b100, 3'b111: begin f23[(0+32'(x[1:0]))] -= ((x[6:5] > ~(x)) ? ({y[(0+32'(x[0:0])) +: 4], 16'(x[(0+32'(x[2:0]))])} << x[0:0]) : (((x[3] inside {0, [3:9]}) || ({4'(y[(0+32'(x[1:0]))])} ==? 4'b001?)) ? (y[(0+32'(x[0:0]))+3 -: 4] | x[(0+32'(x[1:0])) +: 5]) : (y[(0+32'(x[0:0])) +: 4] ^ x))); f23[(0+32'(x[1:0])) +: 1] = 33'($unsigned(y)); end 3'b111: begin f23 = (y[(0+32'(x[1:0]))] & (^(x[(0+32'(x[2:0]))]) & ({4'(1)} !=? 4'b1??1))); f23 = ($unsigned(y[5:1]) & (({4'(y)} ==? 4'b?1??) ? (x - y) : (x - x))); end endcase end endcase end  endfunction
 function automatic logic [32:0] f26(input logic signed [8:0] x, input logic [5:0] y = 6'd55); f26 = 7; unique case (x[1:0]) 2'b11: begin repeat (2) begin casez (x[2:0]) 3'b110, 3'b110: begin f26 = (x ^ (x - (y[2] & x[6]))); f26 = y; end 3'b??0, 3'b010: begin f26 = f23(y[(0+32'(x[1:0]))], .y(64'((y[1+4 -: 5] + y)))); f26 = $signed(x[(0+32'(x[0:0]))+6 -: 7]); end 3'b?1?: begin f26[8 +: 25] = {1{x}}; f26 = x; end endcase f26[(0+32'(x[1:0])) +: 30] = (($countones(31'(8'sh9c)) ^ (x & x)) + x); end f26[12] = ((x >>> x[3:0]) + ({y, y} + (x ^ x[(0+32'(x[2:0]))]))); end 2'b10: begin f26[(0+32'(x[4:0]))+0 -: 1] = (((x[8:2] & 27'd3) == (x ~^ y[5])) ? ((x ~^ y) * x) : {3{x[2]}}); if ((y[(0+32'(x[1:0]))] > x)) begin if ((x inside {1, [1:8]})) begin f26[8] = ((!x[4:1]) ? ((x & y) ^ y[2]) : f23({1{y}}, (x | y))); f26 = ({6'(y)} ==? 6'b0110?1); end f26 = (({6'($signed(y))} ==? 6'b1?1111) ? {1'(x[(0+32'(x[2:0])) +: 2]), x[(0+32'(x[2:0])) +: 2]} : (y[3:1] < x)); end else begin for (int i28 = 0; i28 < 2; i28++) begin if ((((|y) ? y[3:2] : 7) <= x)) continue; begin f26 = 6'd3; f26[(0+32'(x[4:0]))] = $unsigned(y[5]); end end end end 2'b11: begin f26 = x; end endcase return f26 ^ $unsigned(x); endfunction
 un_t29  w30;
 always_comb begin w30 = un_t29'(q11.f0[0]); case (a[1:0]) 2'b01: begin w30.b[1:1] = (q12[(0+32'(a[0:0]))][0][(-2+32'(b[0:0]))] <<< a[1:0]); end 2'b01: begin w30.b = $unsigned(pi); end default: begin if ((^16'(((q12 inside {14, [1:9]}) ? q12 : 5'd0)))) begin case (c[2:0]) 3'b110, 3'b011: begin w30.b[1] = pi; end 3'b001, 3'b010: begin w30.a = pi; end 3'b110: begin w30.a[1:1] = $unsigned(q22); w30.a[(0+32'(b[0:0]))] = $countones(q12[0][0][-1:-1]); end 3'b111: begin w30.b[(0+32'(a[0:0]))+0 -: 1] = ((((b[6] || (pi != b)) ? q5[(3+32'(b[0:0]))] : q5[(3+32'(b[0:0]))]) >>> a[3:0]) + b[4:0]); w30.b[0:0] = 64'(((a[(0+32'(b[2:0]))] <= b[(0+32'(c[2:0]))]) ? {2{e}} : (q5[(3+32'(b[0:0]))] <<< a[1:0]))); end 3'b110: begin w30.a = pi; w30.b = c; end default: begin w30.b = (c[1] ^ {2{4'(c[(0+32'(a[3:0]))])}}); w30.b = (((q5[3] inside {16, [3:16]}) && c[5]) ? a : '1); end endcase end else begin w30.a[0:0] = ((b[2] ? {2{q5[(3+32'(c[0:0]))]}} : (c[(0+32'(c[2:0])) +: 6] <= q5[4])) + {q12[(0+32'(c[0:0]))][(0+32'(b[1:0]))], 4'(q11.f1)}); w30.b[(0+32'(c[0:0]))+0 -: 1] ^= 3; end end endcase w30 = c; end
 st_t42  w43;
 always_comb begin w43 = st_t42'(w30.b[(0+32'(a[0:0])) +: 1]); for (int i44 = 0; i44 < 4; i44++) begin if (a[7]) continue; begin if ((((4'(1) inside {13, [3:28]}) ? q12 : (q5[5] ^ 7)) == (pi & f23(q22.a, e[21:8])))) begin w43.f1.f1.a.f1 = en_t16'(a); w43 = (((q12[(0+32'(a[0:0]))][(0+i44%3) +: 2] - 1) <<< c[1:0]) >> c[0:0]); end else begin for (int i45 = 0; i45 < 3; i45++) begin begin w43.f0[(0+32'(a[0:0]))] = f26(e, .y(((b[5] ? q5[(3+32'(a[0:0]))] : a) >>> a[1:0]))); end end for (int i46 = 0; i46 < 3; i46++) begin begin w43.f0[(0+32'(b[0:0]))][2 +: 2] = {3{34'((((b >= q12[(0+i46%2)][2 +: 2]) && c[0]) ? pi : e))}}; w43.f2 = (b & ((c & q11) ^ (a[5] ? c : pi))); end end end end end w43.f2 = $signed(q12); w43.f3 = en_t37'(25'd2); end
 st_t52  w53;
 always_comb begin w53 = st_t52'({1{q12[0][1 +: 2]}}); for (int i54 = 0; i54 < 4; i54++) begin begin w53 = c; end end end
 en_t1  q5[5:3];
 st_t10  q11;
 logic signed [0:1][3:0][-1:-2] q12;
 un_t21  q22;
 always_ff @(posedge clk) begin repeat (2) begin q5[(3+32'(c[0:0]))] <= en_t1'(c); if ((!w43)) begin if (($countones(pi) < ($unsigned(9'(q12[1][(0+32'(b[1:0]))][(-2+32'(a[0:0]))])) ^ (c | pi)))) begin q5[3] <= en_t1'(e); q5[(3+32'(b[0:0]))] <= en_t1'(3'sb101); end else begin q11.f1 <= en_t1'(~(e)); end end else begin if ((|9'(c[4]))) begin q5[5] <= en_t1'((((q22.a.f2.f0[(0+32'(b[0:0]))] ^ e[(0+32'(c[3:0])) +: 15]) < (q12 << c[0:0])) ? ({2{16'(q5[(3+32'(c[0:0]))])}} ^ w30) : '1)); q11.f1 <= en_t1'(((q12[0][(0+32'(b[1:0]))] * $signed(q11.f1)) & ((q22.a.f0 ^ q22.b) & $unsigned(b[4:0])))); end q11.f1 <= en_t1'(c[(0+32'(a[3:0]))]); end end end
 always_ff @(posedge clk) begin if (((7 | (q5[4] >> b[1:0])) != q5[(3+32'(c[0:0]))])) begin repeat (2) begin priority case (b[2:0]) 3'b011, 3'b111: begin q22.b <= pi; q22.b <= {1{a[3:3]}}; end 3'b000: begin q22 <= ((8'(c) == e) ? ((b inside {27, [1:5]}) ? 8'sh9c : e[(0+32'(b[4:0]))]) : -(w43.f0[1][(0+32'(c[1:0]))])); end 3'b000: begin q22 <= (a[2] ? &((c[8] & c)) : c[(0+32'(b[3:0]))]); end 3'b000: begin q22.b <= w30.a[1:1]; end endcase end end q22.a.f0 <= en_t13'(c); end
 always_ff @(posedge clk) begin repeat (3) begin q12[0] <= e[29:26]; end q12[0] <= $unsigned(w30.a[1:1]); end
 logic [6:0] z1; logic [3:0] z2; g_typ_731000335_s #(.W(3)) u(.clk(clk), .i(e[(0+32'(b[3:0])) +: 22]), .j(q5[5]), .o({z2[3], z1}), .p());
 assign o[0] = 64'(z1);
 assign o[1] = 64'(z2);
 assign o[2] = 64'(w30);
 assign o[3] = 64'(w43);
 assign o[4] = 64'(w53);
 assign o[5] = 64'(q5[3]);
 assign o[6] = 64'(q5[4]);
 assign o[7] = 64'(q5[5]);
 assign o[8] = 64'(q11);
 assign o[9] = 64'(q12);
 assign o[10] = 64'(q22);
 assign h = 64'(z1) ^ 64'(z2) ^ 64'(w30) ^ 64'(w43) ^ 64'(w53) ^ 64'(q5[3]) ^ 64'(q5[4]) ^ 64'(q5[5]) ^ 64'(q11) ^ 64'(q12) ^ 64'(q22);
endmodule
