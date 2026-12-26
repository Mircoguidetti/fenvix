module c(input clk, input rst_n, input [15:0] a1, input [7:0] a2, input [69:0] a3, input [0:0] a4, input [15:0] a5, input [3:0] s0, input [7:0] b8, output [3:0] o0, output [31:0] o1, output [15:0] o2, output [15:0] o3);
logic [31:0] r6;
logic [3:0] r7;
logic [15:0] r8;
logic [15:0] r9;
logic [12:0] r11;
logic [31:0] r12;
logic [15:0] r10;
logic [8:0] v16;
always @(*) begin r10=(16'h8000 + r7); for(int i13=0;i13<4;i13++) r10[i13]=b8[i13%8]^(8'h1 != 8'd128); if(a4) begin r10[15:11]=(r9 % (a2 | 4'd1)); case(r6[24:22]) 3'd0: begin r10[r9[4:3]*4+:4]=(4'h7 / (r7[3:0] | 4'd1)); end 3'd4: begin if(($signed(r12[17:12]) >= $signed(s0))) begin r10[a5[14:13]*4+:4]=a1; r10=(((b8 ^ b8[7:0]) - s0[3:0]) ~^ r7[3:0]); end else r10=r7; end 3'd1: begin if(((!b8 ? s0 : r6) == 8'hff)) r10[13:10]=($signed(b8[5:2]) - (b8 ^ a1[8:5])); end 3'd5: begin if((a1 < 16'h7a55)) begin r10=(((a2 ~^ r8[r8[15:12]]) >= {2'(r8),1'(r11)}) ? r12[b8[5:1]] : ((^r11 ? b8 : r9) - 16'h0)); r10[r6[6:3]]=($signed(r11[7:2]) < $signed(r7[3:0])); end else r10={8'((a4 | {6'(a4),2'(a2)})),8'((8'h1 ^ a5))}; end 3'd2: begin if(|a1) r10=((r12[r6[19:15]] / (a1[7:4] | 4'd1)) >> r11[10:8]); end 3'd7: begin case(r12[21:20]) 2'd3: begin r10=r11[12:0]; end 2'd2: begin r10=(~(r6 - $unsigned($signed(a5) >>> s0[2:0]))); end default: r10[r8[4:2]*2+:2]=(s0[r6[24]*2+:2] - 2'(a3[22:21])); endcase end 3'd6: begin if(($signed(r12) < $signed(6'h1))) r10=(16'h0 % (r12 | 4'd1)); end default: r10[r9[13:11]*2+:2]=((a2 + r8) >> a3[34:32]); endcase end else begin casez(a5[6:3]) 4'b0?1?: r10[a2[2:0]*2+:2]=(!(a4) ? {2{(&r8 && &r7)}} : (a1[s0[3:1]*2+:2] << r9[1])); 4'b110?: r10={12'((!(^a5) ? (12'd1927 / (r9[r12[8:7]*4+:4] | 4'd1)) : (r7[3:0] % (a2[7:4] | 4'd1)))),4'(((r6[a2[6:3]*2+:2] / (a3 | 4'd1)) ^ (4'h8 + a2[6:3])))}; 4'b1?11: r10[8:4]=(|s0 ? $unsigned($signed(r7[3:0]) >>> r6[11:9]) : (r7[3:0] ^ a3)); default:; endcase if(($countones(r12[r6[7:4]*2+:2]) == 4)) r10[a3[3:1]*2+:2]=(($signed(a4) < $signed(r8)) ? (a4 - 2'h1) : (s0[2] ? s0 : 2'd1)); end if(($signed(a2[6:1]) >= $signed(s0))) begin if($onehot(a3)) begin case(s0[2:0]) 3'd0: begin r10=((a5 < {3'(s0[b8[6:5]]),1'(a1[a3[25:22]])}) ? (~(r12 << r9[1])) : ((a2[7:0] - 16'd65535) << r8[8:7])); end 3'd7: begin r10[3:0]=$unsigned($signed(s0) >>> a5[13]); end default: r10[r7[3:1]*2+:2]=$unsigned($signed(r7) >>> a3[29:27]); endcase r10[r12[15:12]]=a1[12]; end else r10=(a1[15:0] / (a1 | 4'd1)); casez(a2[3:0]) 4'b1?1?: r10[7:2]=6'((r11[9:4] ^ r12)); 4'b???0: if((r12 > 32'd1)) r10=(~s0); 4'b??11: if(!((^a5 || !a3))) begin r10[r7[2:1]*4+:4]=$unsigned($signed(a4) >>> r7[2:1]); r10=(!(^a2) ? 16'((r12 << r9[12:11])) : 16'd32768); end else r10=(r8[15:0] / (r8[r11[3:2]*4+:4] | 4'd1)); default:; endcase end else r10[3:0]=a3; end
always @(posedge clk) begin v16=(~((r9[1] || a5[10]) ? (9'd1 ^ 9'h1ff) : (&r12 ? r8 : a4))); if(((a2[6] || !a2) || (a4 < r10))) begin if(|v16) begin v16={2'(($onehot(5'h10) ? (r9 >> r7[3:1]) : (~a1))),7'(((r11[7:1] / (r8 | 4'd1)) - (v16 ~^ r6[7:1])))}; v16={9{(a5[11] || |a1)}}; end else v16[8]=($signed(r11) < $signed(a5)); v16=(((r6 - r9) + r8) - 9'd511); end else if(((r9[11:0] / (s0 | 4'd1)) >= (r12[14:3] - r6[r9[3:1]*4+:4]))) v16=(({8'(a4),1'(r8[r10[13:10]])} << r6[12:11]) ~^ ({9{(r9[r7[3:0]] <= r8[2:0])}} ~^ (r12 - a1[s0[3:1]*2+:2]))); if(!($onehot0(5'h1))) begin r6<=(a2[7:0] % (a2[7:4] | 4'd1)); unique0 case(s0[2:0]) 3'd1: begin r6<=32'((($signed(6'h11) < $signed(r11)) ? 32'(a2) : {4'(r11),28'(a3[50:23])})); end 3'd3: begin r6<={1'((~(&s0 ? a1 : v16[6]))),31'(s0)}; end 3'd7: begin r6<=(r7[3:0] % (r10[13:10] | 4'd1)); end default: r6<=a1; endcase end else r6<=a5[15:0]; if(b8[3]) begin for(int i17=0;i17<3;i17++) r6[i17]<=s0[i17%4]^(&a2 || &s0); r6[a5[8:7]*8+:8]<=(r10 * (v16[8:1] & s0)); end else r6<=r6; end
always @(negedge clk) if(!rst_n) begin r7<=4'd15; r8<=16'hffff; r9<=16'hffff; end else begin r9[5:4]<=(r7 << r10[10:9]); end
always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin r11<=13'h0; r12<=32'h0; end else begin begin r12<=(({9{(r10 < r7)}} - (r12[31:0] / (a3 | 4'd1))) - b8); case(r11[9:7]) 3'd3: begin for(int i18=0;i18<5;i18++) if(($signed(a2[5:0]) < $signed(r8[8:3]))) r11[i18]<=r12[i18%32]^(^r11 || a5[6]); end 3'd4: begin begin r12[r11[4:0]]<=(r11 < 13'h0); r11<=(((r9 < a4) ? r12 : {6'(r12),7'(a4)}) + ((a3[45:34] > r7) ? (r12[24:12] + r6) : r12)); end end default: if(((r9 < 4'h8) || (r7[3] && ^r6))) r12<=($unsigned($signed(a3) >>> r11[5:3]) * ((a4 + a3) << a4)); endcase end for(int i19=0;i19<5;i19++) if((s0 < b8)) r11[i19]<=r8[i19%16]^^r12; end
assign o0=r7;
assign o1=r6;
assign o2=r10;
assign o3=r9;
endmodule
module t(input clk, input rst_n, input [15:0] a1, input [7:0] a2, input [69:0] a3, input [0:0] a4, input [15:0] a5, input [3:0] s0, input [7:0] b8, output [3:0] o0, output [31:0] o1, output [15:0] o2, output [15:0] o3, output [31:0] x0_r6, output [3:0] x0_r7, output [15:0] x0_r8, output [15:0] x0_r9, output [15:0] x0_r10, output [12:0] x0_r11, output [31:0] x0_r12, output [31:0] x1_r6, output [3:0] x1_r7, output [15:0] x1_r8, output [15:0] x1_r9, output [15:0] x1_r10, output [12:0] x1_r11, output [31:0] x1_r12);
wire [3:0] p0_0;
wire [31:0] p0_1;
wire [15:0] p0_2;
wire [15:0] p0_3;
wire [3:0] p1_0;
wire [31:0] p1_1;
wire [15:0] p1_2;
wire [15:0] p1_3;
c u0(.clk, .rst_n, .a1(a1), .a2(a2), .a3(a3), .a4(a4^1'(0)), .a5(a5), .s0(s0), .b8(b8^8'(0)), .o0(p0_0), .o1(p0_1), .o2(p0_2), .o3(p0_3)); c u1(.clk, .rst_n, .a1(a1), .a2(a2), .a3(a3^70'(1)), .a4(p0_0[0]), .a5(a5^16'(1)), .s0(s0), .b8(b8^8'(1)), .o0(p1_0), .o1(p1_1), .o2(p1_2), .o3(p1_3));
assign o0=p0_0^{p1_0};
assign o1=p0_1^{p1_1};
assign o2=p0_2^{p1_2};
assign o3=p0_3^{p1_3};
assign x0_r6=u0.r6;
assign x0_r7=u0.r7;
assign x0_r8=u0.r8;
assign x0_r9=u0.r9;
assign x0_r10=u0.r10;
assign x0_r11=u0.r11;
assign x0_r12=u0.r12;
assign x1_r6=u1.r6;
assign x1_r7=u1.r7;
assign x1_r8=u1.r8;
assign x1_r9=u1.r9;
assign x1_r10=u1.r10;
assign x1_r11=u1.r11;
assign x1_r12=u1.r12;
endmodule
