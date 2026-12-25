//C clk=2
package g_typ_730000100_p; typedef enum logic [3:0] {E2=4'd5,E3=4'd6,E4=4'd13,E5=4'd4} en_t1;
 typedef enum logic [3:0] {E7=4'd4,E8=4'd2,E9=4'd8,E10=4'd7,E11=4'd10} en_t6;
 typedef struct packed { en_t1  f0; logic [17:1] f1; en_t6  f2; } st_t12;
 typedef enum logic [1:0] {E14=2'd0,E15=2'd3,E16=2'd1,E17=2'd2} en_t13;
 typedef struct packed { en_t13  f0; logic [5:1] f1; en_t6  f2; logic [0:1] f3; } st_t18;
 typedef struct packed { logic [7:0] f0; st_t18  f1; } st_t19;
 typedef enum logic [1:0] {E22=2'd3,E23=2'd2,E24=2'd0,E25=2'd1} en_t21;
 typedef enum logic [1:0] {E29=2'd1,E30=2'd3,E31=2'd2,E32=2'd0} en_t28;
 typedef enum logic [2:0] {E34=3'd7,E35=3'd1,E36=3'd3,E37=3'd0,E38=3'd6} en_t33;
 typedef union packed { en_t33  a; logic [2:0] b; } un_t39;
 typedef struct packed { en_t28 [1:0] f0; st_t12 [2:1] f1; un_t39  f2; en_t6 [2:0] f3; } st_t40;
 typedef struct packed { un_t39  f0; un_t39  f1; en_t6  f2; st_t19  f3; } st_t42; endpackage
import g_typ_730000100_p::*;
module g_typ_730000100_s #(parameter W = 4, parameter int K = W*2-1)(input clk, input signed [W-1:0] i, input [K:0] j, output logic [W:0] o, output p); logic signed [K:0] t; always_ff @(posedge clk) begin t <= t + i; o <= t[K -: W] ^ j; end assign p = ^t; endmodule
module g_typ_730000100(input clk, input logic [7:0] a, input logic signed [7:0] b, input logic [15:0] c, input logic [39:0] e, input st_t12 [0:1] pi, output logic [9:0][63:0] o, output logic [63:0] h);
 function automatic logic [15:0] f27(input logic signed [8:0] x, input logic [5:0] y = 6'd48); f27 = ((y[0] + x) << x[3:0]); f27 = -({2{34'(y)}});  endfunction
 st_t40  w41;
 always_comb begin w41 = st_t40'(!($unsigned(a)));  end
 st_t42  w43;
 always_comb begin w43 = st_t42'(e[21]); w43.f1.a = en_t33'('1); end
 en_t33  w44;
 always_comb begin w44 = en_t33'(pi[0].f1); w44 = en_t33'((b[(0+32'(b[1:0]))+1 -: 2] | w41.f3[(0+32'(c[0:0]))])); end
 st_t19  q20[6:3];
 en_t21 [-2:-1] q26;
 always_ff @(posedge clk) begin q20[3].f0 <= ((c[11 +: 4] & q26[-2]) >>> b[0:0]); q26[(-2+32'(c[0:0]))] <= en_t21'(w43.f2); repeat (3) begin if ((a < !(^(q20[(3+32'(c[1:0]))].f1)))) begin q26[-2] <= en_t21'(e); if (($unsigned(16'(a)) >= ({1{w41.f0[(0+32'(c[0:0]))]}} + w41))) begin q20[(3+32'(c[1:0]))] <= ((16'(pi) inside {b[2+2 -: 3], [2:29]}) & (w41.f2 <= w41.f2.a)); end else begin q26[-2] <= en_t21'(3'sb101); q26[(-2+32'(c[0:0]))] <= en_t21'(^(33'(e[16+21 -: 22]))); end end else begin q26[(-2+32'(a[0:0]))] <= en_t21'(((e >> a[3:0]) <= (q26[(-2+32'(a[0:0]))] * 7))); casez (a[2:0]) 3'b001: begin q20[3].f1.f3[1:1] <= (b ~^ $unsigned(q20[6].f0)); end 3'b?0?: begin q26[-1] <= en_t21'((a[2] ? e : w44)); end 3'b?1?, 3'b???: begin q26[-2] <= en_t21'(((pi[1].f1[8:1] << c[1:0]) + (e & 8'(c)))); q20[(3+32'(b[1:0]))].f0[2 +: 1] <= -(e); end 3'b?10: begin q20[(3+32'(a[1:0]))].f0 <= f27(e, $signed(16'(e[35:18]))); q26[(-2+32'(b[0:0]))] <= en_t21'($signed(w44)); end 3'b?01, 3'b?11: begin q26[(-2+32'(c[0:0]))] <= en_t21'(e[(0+32'(b[3:0])) +: 15]); end default: begin q26[(-2+32'(b[0:0]))] <= en_t21'(q26[(-2+32'(c[0:0]))]); end endcase end if (b[2]) begin q20[6].f0 <= (((b - c) ~^ (a[0] - b)) - {4'(e[(0+32'(b[3:0])) +: 14]), 31'(w44)}); q20[6] <= st_t19'{f0: c, f1: st_t18'(q26[(-2+32'(a[0:0]))])}; end else begin if (($signed(b) <= w43.f2)) begin q20[5] <= {1'(w44), w43.f0.a}; end else begin q20[(3+32'(c[1:0]))].f0 <= 7; q26[-1] <= en_t21'((((24'd3 ^ a) ^ (w41.f1[(1+32'(c[0:0]))].f0 * w41)) + (a[1] ? (w44 == w43) : a[2]))); end q26[(-2+32'(c[0:0]))] <= en_t21'((c[2] ? ((11'd3 - q20[(3+32'(c[1:0]))].f1) << c[3:0]) : c)); end end end
 logic [6:0] z1; logic [3:0] z2; g_typ_730000100_s #(.W(12)) u(.clk(clk), .i(q20[4].f0), .j(w43.f3.f0), .o({z2[0], z1[4:0]}), .p());
 assign o[0] = 64'(z1);
 assign o[1] = 64'(z2);
 assign o[2] = 64'(w41);
 assign o[3] = 64'(w43);
 assign o[4] = 64'(w44);
 assign o[5] = 64'(q20[3]);
 assign o[6] = 64'(q20[4]);
 assign o[7] = 64'(q20[5]);
 assign o[8] = 64'(q20[6]);
 assign o[9] = 64'(q26);
 assign h = 64'(z1) ^ 64'(z2) ^ 64'(w41) ^ 64'(w43) ^ 64'(w44) ^ 64'(q20[3]) ^ 64'(q20[4]) ^ 64'(q20[5]) ^ 64'(q20[6]) ^ 64'(q26);
endmodule
