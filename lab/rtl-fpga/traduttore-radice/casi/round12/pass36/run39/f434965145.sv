module case_434965145(input clk, input rst_n, input [7:0] a1, input [15:0] a2, input [15:0] a3, input [3:0] s0, input [7:0] b8, output [37:0] o0, output [6:0] o1, output [7:0] o2, output [2:0] o3, output [12:0] o4, output [12:0] o5);
logic [12:0] r5;
logic [0:0] r6;
logic [15:0] r7;
logic [3:0] r8;
logic [12:0] r9;
logic [6:0] r10;
logic [7:0] r11;
wire [37:0] s14o;
typedef enum logic [1:0] {As14,Bs14,Cs14} Es14; typedef struct packed {logic v; logic [2:0] t; logic [3:0][7:0] d; Es14 e;} Ts14; Ts14 s14,s14n; Ts14 s14q[4];
function automatic logic [7:0] fn4(input logic [3:0] a0, input logic [3:0] a1, input logic [4:0] a2); logic [7:0] v; v=(((a0 >> a0[3:1]) * (a1[3:0] << a0[1])) + a1); for(int i=0;i<5;i++) if((2'd1 < a0[a1[3:2]])) v={v[6:0],v[7]^a0[i%4]}; else v=v^(a1[3:0] ~^ a2); return v; endfunction
logic [2:0] dv; always_ff @(posedge clk or negedge rst_n) if(!rst_n) dv<=0; else dv<=dv+1; wire dck=dv[1];
assign r10=((($signed(a1[5:0]) >= $signed(r8[3:0])) ? fn4(r6, a2, dv) : (r5[10:4] / (b8 | 4'd1))) - (r7[r9[7:4]] + ((^a3 || !r8) ? r9 : (r6 ~^ r5))));
assign r11=r6;
always @(posedge dck) if(!rst_n) begin r5<=13'h160b; r6<=1'h0; end else begin r6<=(((r11[2] ? r5[5] : r10[3]) + 1'h0) * (~(r7[6] ~^ r7))); casez(s0[3:0]) 4'b1?1?: if(|a1) if(!r7) begin r5<=s0; r5[3]<=|b8; end else r5<=r11; 4'b1111: if((!r10 || ($countones(r9[11:4]) > 4))) begin begin r6<=r9; r6<=(~(~(r8[3] ^ s0))); end begin r5<=($signed(b8) * b8[7:0]); r6<=a1; end end else for(int i12=0;i12<1;i12++) if((a2 inside {16'h0,[64:128]})) r6[i12]<=a3[i12%16]^(r6 <= a2); 4'b0?1?: r6<=(~((dv + r6) ^ (&r8 ? b8 : 1'h1))); default:; endcase end
always_ff @(posedge dck or negedge rst_n) if(!rst_n) begin r7<=16'hffff; r8<='1; r9<=13'd4096; end else begin for(int i13=0;i13<2;i13++) r8[i13]<=b8[i13%8]^(r10 <= r11); r8<=(!((r5[11:0] > 12'd1)) ? {3'(fn4(r7[9:6], r9, r10)),1'((r10[3] * a1))} : ((4'hf >> r7[3:2]) >> r11[4:3])); end
always_comb begin s14n=s14; if((|r7 && !(s0[1]))) s14n.d[r11[1:0]]=r9; s14n.v=!s14.v; case(s14.e) As14: s14n.e=Bs14; Bs14: if(!r7) s14n.e=Cs14; else s14n.t=((a2 + r10) >> r11[2]); default: s14n='{v:(r5 >= b8),t:3'((r9 ^ a2)),d:32'((r11 << dv[1:0])),e:As14}; endcase end
always_ff @(posedge dck or negedge rst_n) if(!rst_n) s14<='0; else s14<=s14n; always_ff @(posedge clk) begin s14q[r5[11:10]]<=s14; if((r6 > r11)) s14q[r10[5:4]].d[r8[1:0]]<=((r9 + 8'h3a) >> r9[7:5]); end
assign s14o=s14q[a3[13:12]]^s14n;
assign o0=s14o;
assign o1=r10;
assign o2=r11;
assign o3=dv;
assign o4=r5;
assign o5=r9;
endmodule
