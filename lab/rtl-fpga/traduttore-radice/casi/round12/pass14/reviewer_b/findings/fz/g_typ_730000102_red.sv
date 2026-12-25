package g_typ_730000102_p; typedef enum logic [1:0] {E2=2'd2,E3=2'd0,E4=2'd1,E5=2'd3} en_t1;
 typedef union packed { en_t1  a; } un_t6;
 typedef union packed { un_t6  a; } un_t7;
 typedef enum logic [3:0] {E9=4'd13,E10=4'd8,E11=4'd12} en_t8;
 typedef struct packed { un_t6  f0; } st_t14; endpackage
import g_typ_730000102_p::*;
module g_typ_730000102(input clk, input logic [7:0] a, input logic signed [7:0] b, input logic [15:0] c, input logic [39:0] e, input un_t7  pi, output logic [5:0][63:0] o, output logic [63:0] h);
 logic [5:3][0:3][1:0] w18;
 always_comb begin w18 = a; {w18, w18} = 1; end
 en_t8  q16;
 assign h = 64'(b) ^ 64'(b) ^ 64'(b) ^ 64'(w18) ^ 64'(b) ^ 64'(b);
endmodule
