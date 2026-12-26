// t - clk=2
module c(input clk, input rst_n, input [69:0] a1, input [0:0] a2, input [11:0] a3, input [0:0] a4, input [3:0] s0, input [7:0] b8, output [7:0] o0, output [0:0] o1, output [7:0] o2);
logic [15:0] r5;
logic signed [3:0] r6;
logic [127:0] r9;
logic [7:0] r12;
logic [7:0] r7;
logic [0:0] r8;
logic [7:0] r10;
logic [0:0] r11;
logic [31:0] m13 [0:3];
wire [31:0] q14;
logic lt; always_latch if(!clk) lt=|a3; wire gck=clk&lt;
assign r7=$unsigned($signed(r6) >>> r5[10:8]);
assign r8=(~a2);
always @(*) begin r10=(a1 ^ a2); r11=(1'd1 % (r8 | 4'd1)); r11=a2; r10[a1[4:3]*2+:2]=((!a3 ? a3 : 2'h1) * (2'h1 ^ s0[a3[1:0]])); r11=$signed(r6); end
always_ff @(posedge clk) begin if((r10 inside {8'hff,[64:128]})) m13[r5[5:4]][15:0]<=(a4 >> r10[2:0]); if((b8 inside {8'h80,[64:128]})) m13[s0[3:2]]<=({9{(r6[3:0] != b8)}} ~^ a2); end
assign q14=m13[r6[1:0]];
always @(posedge gck) if(!rst_n) begin r5<=16'd65535; r6<='1; end else begin if(((r8 ^ s0) == (r6 << s0[2:1]))) case(b8[4:2]) 3'd0: begin r5[s0[3:0]]<=(|r7 || &s0); end 3'd4: begin r5<=((a2 / (s0 | 4'd1)) ^ (r6 % (a3[6:3] | 4'd1))); end 3'd1: begin r6<={2'((q14 << r5[15:13])),2'($signed(r5))}; end 3'd2: begin r5[3:2]<=(~r5[r7[3:0]]); end 3'd3: begin r5<=(((r12 % (q14 | 4'd1)) | (~16'd46150)) - ((16'd45352 - a1) * 16'd65535)); end 3'd7: begin r6[3:0]<=((r11 | r5) << b8[5:3]); end 3'd5: begin r6<={2'((r10 % (r6[3:0] | 4'd1))),2'((~{2{a4}}))}; end default: r5[r7[7:5]*2+:2]<=((r12 << a1[2:1]) << r7[6:4]); endcase if((r10[7:4] < (~4'd2))) begin begin begin r5<=(((a1 & r5[15:0]) + (~r11)) + (s0 / (a1 | 4'd1))); r6<=('0 * ((4'h0 + r6[3:0]) + (a4 * a4))); end r6[r10[4:3]]<=(^r6 && ^b8); end r5[q14[27:24]]<=a2; end else if(((r10[4:3] ^ a4) != 2'(b8[a3[1:0]*2+:2]))) begin casez(s0[3:0]) 4'b0???: r6[1:0]<=(a2 ? (q14[17:16] << r6[2:0]) : (b8[4:3] + r12)); 4'b?0?1: r6[1:0]<=((2'h1 | a4) << r6[1]); 4'b0?10: r5[r9[11:9]*2+:2]<=((r11 ~^ r9) | (r11 - r11)); default:; endcase if(!s0) begin r5<=((($signed(s0[3:0]) < $signed(r11)) ? (r9 / (4'h8 | 4'd1)) : (!r9 ? 16'd0 : 16'h1)) - ((r11 ^ q14) - r6)); r5<=(~(a1 ^ 16'(r6))); end else r6[3:1]<=((a3 % (r11 | 4'd1)) ^ (r7 % (r12[r8*4+:4] | 4'd1))); end else if((r11 || (r11 inside {1'h1,[0:1]}))) r6[r6[1:0]]<=&s0; end
always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin r9<=40'hcba66063e1; end else begin case(a1[8:6]) 3'd6: begin r9<=r7; end 3'd0: begin r9[120:3]<=((a3 << q14[27:25]) + $unsigned($signed(r11) >>> r5[11:10])); end 3'd7: begin r9[a1[18:12]]<=!(r8); end default: if(($countones(a3) > 3)) begin r9<=(((~r10[7:0]) | (r8 - s0[3:0])) ~^ ((40'h8000000000 - r8) ^ (r8 ^ r6[3:0]))); r9[57:28]<=((~a1[50:21]) & r8); end else r9<=(^r6 ? a3[11:0] : a3); endcase for(int i17=0;i17<5;i17++) r9[i17]<=r10[i17%8]^(s0 <= b8[s0[1:0]*2+:2]); end
always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin r12<=8'd206; end else begin r12<={8{(r6[3] && q14[19])}}; if(((r11 % (q14 | 4'd1)) < r12)) begin if(((a4 & q14) <= r10)) begin for(int i18=0;i18<3;i18++) if((r11 <= s0)) r12[i18]<=s0[i18%4]^($signed(6'd6) < $signed(6'd23)); casez(a1[14:11]) 4'b?11?: r12<={3'(a3),5'(((r7 & r5[s0[3:1]*2+:2]) ^ s0))}; 4'b0???: r12[6:4]<=((a4 || &r5) ? {3{^r7}} : a2); 4'b101?: r12<=(^r10 ? (a2 % (4'hc | 4'd1)) : ((a4 << a3[3]) * (r9 - s0[3:0]))); default:; endcase end else begin r12<=(((a3[11:0] - r8) >= (q14 & r8)) ? ((r5[b8[7:6]*4+:4] + 8'hff) - (r11 ~^ r5)) : {7'({2'(a3[10:9]),5'(r12)}),1'($unsigned($signed(r9[r12[6:0]]) >>> r10[7:5]))}); r12<=a3; end casez(r7[5:2]) 4'b??11: if(($signed(a1[45:40]) < $signed(r11))) r12[2:1]<=r5[7:6]; 4'b?1?0: if(($signed(r6[r10[2]*2+:2]) < 3'(3'd4))) begin r12[a1[48:46]]<=(s0 >= b8[7:0]); r12<=8'h15; end else r12<=a2; 4'b000?: r12[4:0]<=((^r5 ? r8 : q14) ^ (r12[6:2] ^ r8)); default:; endcase end else r12<={5'(r11),3'(((q14 % (r12 | 4'd1)) ~^ $unsigned($signed(s0) >>> r10[2:1])))}; end
assign o0=r10;
assign o1=r8;
assign o2=r12;
endmodule
module t(input clk, input rst_n, input [69:0] a1, input [0:0] a2, input [11:0] a3, input [0:0] a4, input [3:0] s0, input [7:0] b8, output [7:0] o0, output [0:0] o1, output [7:0] o2);
wire [7:0] p0_0;
wire [0:0] p0_1;
wire [7:0] p0_2;
wire [7:0] p1_0;
wire [0:0] p1_1;
wire [7:0] p1_2;
c u0(.clk, .rst_n, .a1(a1), .a2(a2), .a3(a3), .a4(a4), .s0(s0^4'(0)), .b8(b8), .o0(p0_0), .o1(p0_1), .o2(p0_2)); c u1(.clk, .rst_n, .a1(a1), .a2(p0_0[0]), .a3(a3), .a4(p0_0[0]), .s0(s0), .b8(b8), .o0(p1_0), .o1(p1_1), .o2(p1_2));
assign o0=p0_0^{p1_0};
assign o1=p0_1^{p1_1};
assign o2=p0_2^{p1_2};
endmodule

