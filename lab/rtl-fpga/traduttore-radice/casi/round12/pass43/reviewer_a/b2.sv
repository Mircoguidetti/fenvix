module c1(input clk, input [3:0] b, input [3:0][3:0] t, input [1:0] sel, op, output logic [4:0] y);
 typedef struct packed {logic v; logic [3:0] tag;} e_t; e_t n [4];
 always_comb for (int i=0;i<4;i++) case (op) 0: n[i]=0; default: {n[i].v, n[i].tag} = {b[i], t[i]}; endcase
 assign y = n[sel];
endmodule
module c2(input clk, input [3:0] b, input [3:0][3:0] t, input [1:0] sel, op, output logic [4:0] y);
 typedef struct packed {logic v; logic [3:0] tag;} e_t; e_t n [4];
 always_comb for (int i=0;i<4;i++) if (op==1) begin n[i]=0; if (b[i]) continue; n[i].v=1; end else {n[i].v, n[i].tag} = {b[i], t[i]};
 assign y = n[sel];
endmodule
module c3(input clk, input [3:0] b, input [3:0][3:0] t, input [1:0] sel, op, output logic [4:0] y);
 logic [4:0] n [4];
 always_comb for (int i=0;i<4;i++) begin n[i]=0; if (b[i]) continue; {n[i][4], n[i][3:0]} = {b[i], t[i]}; end
 assign y = n[sel];
endmodule
module c4(input clk, input [3:0] b, input [3:0][3:0] t, input [1:0] sel, op, output logic [4:0] y);
 logic [4:0] n [4];
 always_comb for (int i=0;i<4;i++) begin n[i]=0; if (sel == i) n[i][3] = n[i][2] | b[0]; {n[i][4], n[i][2:0]} = {b[i], t[i][2:0]}; end
 assign y = n[sel];
endmodule
module c5 (input clk, input [3:0] a, b, input [7:0] d, input [1:0] sel, op, output logic [31:0] y);
 typedef struct packed {logic v; logic [3:0] tag; logic [7:0] d; logic [2:0] cnt;} e_t; 
 e_t q [4], n [4];
 always_comb begin
  for (int i=0;i<4;i++) if (op==0) n[i]=q[i]; else begin n[i].d = d; n[i].cnt = 3'(i); {n[i].v, n[i].tag} = {b[i], q[i].tag}; end
 end
 always_ff @(posedge clk) q <= n;
 assign y = 32'(q[sel]);
endmodule
module c6 (input clk, input [3:0] a, b, input [7:0] d, input [1:0] sel, op, output logic [31:0] y);
 typedef struct packed {logic v; logic [3:0] tag; logic [7:0] d; logic [2:0] cnt;} e_t; 
 e_t q [4], n [4];
 always_comb begin
  for (int i=0;i<4;i++) begin n[i]=q[i]; if (a[i]) continue; {n[i].v, n[i].tag} = {b[i], q[i].tag}; end
 end
 always_ff @(posedge clk) q <= n;
 assign y = 32'(q[sel]);
endmodule
