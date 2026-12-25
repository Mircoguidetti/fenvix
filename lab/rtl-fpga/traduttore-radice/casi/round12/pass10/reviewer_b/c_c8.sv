module c8(input clk, rst, input [7:0] rx, input rxv, output logic [47:0] da, sa, output logic [15:0] et, output logic [31:0] ip [2], output logic ok, bad, output logic [15:0] ck, output logic [10:0] len);
 typedef struct packed {logic [3:0] ver, ihl; logic [7:0] tos; logic [15:0] tl, id, fl; logic [7:0] ttl, pr; logic [15:0] ck; logic [31:0] s, d;} ip_t;
 typedef union packed {ip_t f; logic [159:0] b; logic [19:0][7:0] y;} u_t; u_t h; logic [5:0] n; enum {P,E,I,D} st; logic [16:0] s;
 always_ff @(posedge clk) if (rst) begin st<=P; n<=0; ok<=0; bad<=0; ck<=0; len<=0; end else if (rxv) begin ok<=0; bad<=0; n<=n+1; case (st)
  P: if (rx==8'hd5) begin st<=E; n<=0; end E: begin if (n<6) da<={da[39:0],rx}; else if (n<12) sa<={sa[39:0],rx}; else et<={et[7:0],rx}; if (n==13) begin st<= I; n<=0; ck<=0; end end
  I: begin h.y[19-n[4:0]]<=rx; if (n[0]) begin ck<=s[15:0]+16'(s[16]); end if (n==19) begin st<=D; len<= {h.f.tl[10:0]}-11'd20; end end
  D: begin ok<= h.f.ver==4 && ck=='1; bad<= !(h.f.ver==4 && ck=='1); ip[0]<=h.f.s; ip[1]<=h.f.d; len<=len-1; if (len<=1) begin st<=P; n<=0; end end endcase end
 assign s = ck + {h.y[20-n[4:0]], rx}; endmodule
