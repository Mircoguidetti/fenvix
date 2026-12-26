module c(input clk, input rst_n, input [15:0] a1, input [11:0] a2, input [7:0] a3, input [4:0] a4, input [3:0] s0, input [7:0] b8, output [95:0] o0, output [7:0] o1, output [7:0] o2);
logic [95:0] r9;
logic [7:0] r10;
logic [6:0] r11;
logic [7:0] r6;
logic [3:0] r7;
logic [7:0] r8;
logic [3:0] m16 [0:15];
wire [3:0] q17;
logic [15:0] v19;
function logic [3:0] fn5(input logic [7:0] a0, input logic [3:0] a1); logic [3:0] v; v=((($signed(a1) >= $signed(a0[a1[2:1]*2+:2])) ? a0[a0[3:2]*2+:2] : a0) - ((a0 | a0) >> a1[3])); for(int i=0;i<4;i++) if((|a0 && a0[2])) v={v[2:0],v[3]^a0[i%8]}; else v=v^(a1[1] ? a0 : a1[3:0]); return v; endfunction
logic [2:0] dv; always_ff @(posedge clk or negedge rst_n) if(!rst_n) dv<=0; else dv<=dv+1; wire dck=dv[1];
always @(*) begin r6=(b8 | s0); r7=a1[a1[14:11]]; r8=(r9[53] ? a4 : dv); if(((a3[0] ? a1 : 4'h8) < (4'he - r10))) begin r7[2:1]=((r10[r9[38:37]*2+:2] & r11[4:3]) | (b8[7:6] + dv[1:0])); begin casez(r9[77:74]) 4'b100?: r6=(((8'hff <= b8) || ($signed(r11) < $signed(a4[4:0]))) ? ((a4 >> a2[2:0]) >> a4[2:0]) : ((dv[2] ? a4[4:0] : b8[7:0]) + (^s0 ? r10 : s0))); 4'b1??0: r7=$unsigned($signed(r10[3:0]) >>> a1[1]); 4'b00?0: r8=fn5((r9 + a3), (a3[2] ? a1 : a2)); default:; endcase for(int i12=0;i12<4;i12++) if((s0 <= r9)) r7[i12]=a4[i12%5]^(|a4 || !a4); end end else r7[1:0]=(~(!b8 ? a2 : s0)); if(({2'(a3[r10[5:3]]),1'(r11)} > {3{(b8 <= a3)}})) begin r6=a1[dv[2:1]*4+:4]; r8[a2[1:0]*2+:2]=((dv[2:1] % (4'h0 | 4'd1)) ~^ fn5(a1, b8)); end else r6=r11; if(!((b8 < r10))) begin for(int i13=0;i13<2;i13++) r8[i13]=a3[i13%8]^(a1 < 16'd65535); for(int i14=0;i14<3;i14++) if((b8 > 8'h80)) r7[i14]=a4[i14%5]^$onehot0(5'h1a); end else for(int i15=0;i15<4;i15++) if((r10 > 8'h1)) r7[i15]=r11[i15%7]^$onehot(a1); end
always @(posedge clk) if((3'h0 >= a3)) m16[r10[7:4]]<=((r7 ^ r6[dv[2:0]]) - (a1 - a4[4:1]));
assign q17=m16[r11[3:0]]^r6;
always @(posedge dck) begin v19={12'('0),4'((($signed(6'h20) >= $signed(r11)) ? {3'(r10[b8[2:0]]),1'(r10)} : r8[3:0]))}; v19=r8[7:0]; begin r9[62:25]<={36'({7'(a4[4:0]),29'(r6)}),2'(fn5(8'hff, a1[r8[7:6]*4+:4]))}; unique0 case(q17[2:1]) 2'd0: begin r10[b8[4:3]*2+:2]<=(a3 % (a1 | 4'd1)); end 2'd2: begin r9<=s0; end 2'd1: begin r10<=(((v19 << a4[3]) | {5'(q17),3'(a4[2:0])}) + ((s0[3] || |r11) ? (r10 << q17[2:0]) : (8'h80 << dv[2:0]))); end default: r10[dv[2:1]*2+:2]<=(('0 ^ dv) << s0[3]); endcase end r11[5:5]<=$unsigned($signed(dv) >>> dv[2]); end
assign o0=r9;
assign o1=r6;
assign o2=r10;
endmodule
module t(input clk, input rst_n, input [15:0] a1, input [11:0] a2, input [7:0] a3, input [4:0] a4, input [3:0] s0, input [7:0] b8, output [95:0] o0, output [7:0] o1, output [7:0] o2);
wire [95:0] p0_0;
wire [7:0] p0_1;
wire [7:0] p0_2;
wire [95:0] p1_0;
wire [7:0] p1_1;
wire [7:0] p1_2;
c u0(.clk, .rst_n, .a1(a1^16'(0)), .a2(a2), .a3(a3^8'(0)), .a4(a4), .s0(s0^4'(0)), .b8(b8^8'(0)), .o0(p0_0), .o1(p0_1), .o2(p0_2)); c u1(.clk, .rst_n, .a1(a1), .a2(a2), .a3(a3^8'(1)), .a4(a4), .s0(s0), .b8(b8), .o0(p1_0), .o1(p1_1), .o2(p1_2));
assign o0=p0_0^{p1_0};
assign o1=p0_1^{p1_1};
assign o2=p0_2^{p1_2};
endmodule
