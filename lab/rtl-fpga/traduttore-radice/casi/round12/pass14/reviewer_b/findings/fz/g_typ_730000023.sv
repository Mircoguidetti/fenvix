//C clk=2
package g_typ_730000023_p; typedef union packed { logic signed [0:6] a; logic [6:0] b; } un_t1;
 typedef union packed { un_t1  a; logic [6:0] b; } un_t4;
 typedef struct packed { logic [17:-2] f0; logic [6:0] f1; un_t4  f2; } st_t12;
 typedef enum logic [1:0] {E15=2'd3,E16=2'd0,E17=2'd2,E18=2'd1} en_t14;
 typedef enum logic [1:0] {E20=2'd2,E21=2'd1,E22=2'd3,E23=2'd0} en_t19;
 typedef struct packed { logic [3:15] f0; en_t19  f1; } st_t24;
 typedef struct packed { en_t14  f0; st_t24  f1; st_t12 [3:4] f2; st_t24  f3; } st_t25; endpackage
import g_typ_730000023_p::*;
module g_typ_730000023_s #(parameter W = 4, parameter int K = W*2-1)(input clk, input signed [W-1:0] i, input [K:0] j, output logic [W:0] o, output p); logic signed [K:0] t; always_ff @(posedge clk) begin t <= t + i; o <= t[K -: W] ^ j; end assign p = ^t; endmodule
module g_typ_730000023(input clk, input logic [7:0] a, input logic signed [7:0] b, input logic [15:0] c, input logic [39:0] e, input logic [7:3] pi, output logic [13:0][63:0] o, output logic [63:0] h);
 function automatic logic [4:0] f6(input logic signed [8:0] x, input logic [5:0] y = 6'd62); f6 = ((y[(0+32'(x[0:0])) +: 4] ==? 4'b1?00) ? $unsigned(x) : $signed(y[2:0])); f6 = 1;  endfunction
 function automatic logic [4:0] f7(input logic signed [8:0] x, input logic [5:0] y = 6'd35); f7 = x[4]; f7[(0+32'(x[1:0]))+0 -: 1] = y;  endfunction
 un_t1  w8;
 always_comb begin w8 = un_t1'(((64'(a) << b[3:0]) + (pi[5:5] + (c[(0+32'(c[2:0])) +: 9] >> b[0:0])))); if ((&34'((pi[6:4] << b[1:0])))) begin w8.a[3:6] = f6(((q5 + q5.a.a) ~^ $unsigned(e))); w8 = f7((b[3] ? (q5.b <<< c[3:0]) : (q5 >> b[2:0])), {2{e}}); end else begin w8 = pi; end if (b[7]) begin if ((((c[5] | e) <= (e ^ a[(0+32'(b[2:0]))])) || b[3])) begin w8.a = (e[0 +: 25] | pi); for (int i9 = 0; i9 < 2; i9++) begin begin w8.a = (1 >>> c[0:0]); w8.b[0 +: 5] = (a[3] || (!c)); end end end end else begin for (int i10 = 0; i10 < 5; i10++) begin begin w8 = (q2[2][(3+32'(a[0:0])) +: 2] | ($unsigned(q5.a) >>> b[0:0])); for (int i11 = 0; i11 < 3; i11++) begin begin w8.a[(0+32'(a[1:0]))] = ($signed(pi[3+2 -: 3]) | a); end end end end case (b[2:0]) 3'b001: begin w8.b = ((b[6] || (|b[(0+32'(a[2:0]))])) || (1'(pi) ==? 4'b1?00)); end 3'b010: begin if (((-1 > b) && (^4'(3'sb101)))) begin w8.a[(0+32'(a[1:0]))] = (a | {q5, 34'(q5.b)}); end else begin w8.b = e[(0+32'(b[4:0]))]; end {w8.b, w8.a} = q2[(0+32'(c[1:0]))][5].a; end 3'b110: begin w8 = (((q3[0] ^ e) != e[(0+32'(c[3:0])) +: 11]) ? q3[(0+32'(b[1:0]))] : {b, 9'(a)}); end default: begin w8 = ({2{e}} * c); end endcase end end
 st_t12  w13;
 always_comb begin w13 = st_t12'((a ~^ (q5.a.a[1:2] >>> a[2:0])));  end
 st_t25  w26;
 always_comb begin w26 = st_t25'(w13.f1);  end
 un_t1 [3:6] q2[3:0];
 logic [8:0] q3[3:0];
 un_t4  q5;
 always_ff @(posedge clk) begin for (int i27 = 0; i27 < 4; i27++) begin if (({4'(w13.f2), q2[(0+32'(a[1:0]))]} != $signed(16'(q3[(0+32'(b[1:0]))][8:8])))) break; begin q5.a.a <= b[7:2]; end end q2[(0+32'(a[1:0]))][(3+32'(b[1:0]))].a[2:5] <= ((a[7:2] * $signed(w26)) ~^ (q3[2] - $unsigned(e))); for (int i28 = 0; i28 < 5; i28++) begin begin if (c[7]) begin if (b[5]) begin q5 <= $signed(c[(0+32'(b[3:0]))]); q5.b <= $countones(w26.f0); end end end end q5.a.a <= ($signed(w8.a) ^ ((c[10] | w8.a) * w13)); end
 always_ff @(posedge clk) begin unique case (c[2:0]) 3'b000, 3'b011: begin q3[0] <= {w26.f1.f0, q5.a.b}; q3[2][0:0] <= w13; end 3'b001: begin {q3[0], q3[(0+32'(a[1:0]))]} <= ((a[6] ? w13.f1 : {e, q5.b}) << a[2:0]); end endcase end
 logic [6:0] z1; logic [3:0] z2; g_typ_730000023_s #(.W(3)) u(.clk(clk), .i(c), .j(4'($unsigned(w26.f3.f0))), .o({z2[2], z1[4:0]}), .p());
 assign o[0] = 64'(z1);
 assign o[1] = 64'(z2);
 assign o[2] = 64'(w8);
 assign o[3] = 64'(w13);
 assign o[4] = 64'(w26);
 assign o[5] = 64'(q2[0]);
 assign o[6] = 64'(q2[1]);
 assign o[7] = 64'(q2[2]);
 assign o[8] = 64'(q2[3]);
 assign o[9] = 64'(q3[0]);
 assign o[10] = 64'(q3[1]);
 assign o[11] = 64'(q3[2]);
 assign o[12] = 64'(q3[3]);
 assign o[13] = 64'(q5);
 assign h = 64'(z1) ^ 64'(z2) ^ 64'(w8) ^ 64'(w13) ^ 64'(w26) ^ 64'(q2[0]) ^ 64'(q2[1]) ^ 64'(q2[2]) ^ 64'(q2[3]) ^ 64'(q3[0]) ^ 64'(q3[1]) ^ 64'(q3[2]) ^ 64'(q3[3]) ^ 64'(q5);
endmodule
