module a7(input clk, input rst, input [7:0] in, input iv, output logic [15:0] out, output logic ov, output logic [2:0] st); // packet parser with struct and nested case
 typedef struct packed { logic [3:0] ver; logic [3:0] len; } hd_t; typedef enum {H,L,P,C} s_t; s_t s; hd_t h; logic [3:0] n; logic [7:0] ck; logic [15:0] sr;
 always_ff @(posedge clk) begin ov<=0; if(rst) begin s<=H; n<='0; ck<='0; end else if(iv) begin ck<=ck^in; case(s) H: begin h<=in; ck<=in; if(in[7:4] inside {4'd4,4'd6}) s<=hd_t'(in).len==0 ? C : P; n<=0; end
  P: begin sr<={sr[7:0],in}; n<=n+1; if(n+1==h.len) s<=C; end C: begin s<=H; if(ck==in) begin ov<=1; out<=h.ver==4?sr:~sr; end end default: s<=H; endcase end end assign st=3'(s); endmodule
