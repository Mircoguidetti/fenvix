// tiny riscv-like cpu, single cycle, with rom in case and byte writes
module t(input clk, input rst, input [7:0] io_in, output reg [31:0] out, output [7:0] pc_o, output trap);
  reg [31:0] rf [0:15]; reg [7:0] pc; reg [31:0] dm [0:15]; reg [31:0] ins; integer k;
  always @* case (pc[6:2]) 0: ins=32'h00500093; 1: ins=32'h00108133; 2: ins=32'h40110233; 3: ins=32'h0020a023; 4: ins=32'h00208a23; 5: ins=32'h0000a283; 6: ins=32'h4012d313; 7: ins=32'h00629463; 8: ins=32'h00131393; 9: ins={24'h0,8'h0f}^32'h7c; 10: ins={12'h0,5'd5,3'b100,5'd8,7'h13}|{io_in,24'h0}; 11: ins=32'hfe5086e3; 12: ins=32'h0073a4b3; 13: ins=32'hfcdff06f; default: ins=32'h13; endcase
  wire [6:0] op=ins[6:0]; wire [2:0] f3=ins[14:12]; wire [3:0] rd=ins[10:7], rs1=ins[18:15], rs2=ins[23:20];
  wire [31:0] a = rs1==0 ? 0 : rf[rs1], b = rs2==0 ? 0 : rf[rs2];
  wire signed [31:0] immi = $signed(ins[31:20]), imms = $signed({ins[31:25],ins[11:7]}), immb = $signed({ins[31],ins[7],ins[30:25],ins[11:8],1'b0}), immj=$signed({ins[31],ins[19:12],ins[20],ins[30:21],1'b0});
  wire [31:0] b2 = op[5] ? b : immi; reg [31:0] y; wire [31:0] ad = a + (op[5] ? imms : immi); reg tk;
  always @* begin case (f3) 0: y = (op[5]&ins[30]) ? a-b2 : a+b2; 1: y = a << b2[4:0]; 2: y = $signed(a) < $signed(b2); 3: y = a < b2; 4: y = a^b2; 5: y = ins[30] ? $signed(a) >>> b2[4:0] : a >> b2[4:0]; 6: y = a|b2; 7: y=a&b2; endcase
    case (f3) 0: tk = a==b; 1: tk = a!=b; 4: tk = $signed(a)<$signed(b); 5: tk = $signed(a)>=$signed(b); 6: tk=a<b; 7: tk=a>=b; default: tk=0; endcase end
  wire [31:0] lw = dm[ad[5:2]] >> {ad[1:0],3'b0}; wire [31:0] ld = f3==2 ? lw : f3[1:0]==0 ? {{24{lw[7]&~f3[2]}},lw[7:0]} : {{16{lw[15]&~f3[2]}},lw[15:0]};
  wire [3:0] be = f3==2 ? 4'hf : f3==1 ? 4'h3<<ad[1:0] : 4'h1<<ad[1:0];
  assign trap = !(op==7'h13||op==7'h33||op==7'h03||op==7'h23||op==7'h63||op==7'h6f); assign pc_o=pc;
  always @(posedge clk) if (rst) begin pc<=0; out<=0; for (k=0;k<16;k=k+1) rf[k]<=0; end else begin
    pc <= op==7'h6f ? pc+immj[7:0] : (op==7'h63&&tk) ? pc+immb[7:0] : pc+4;
    if (op==7'h13||op==7'h33) rf[rd] <= y; else if (op==7'h03) rf[rd] <= ld; else if (op==7'h6f) rf[rd] <= pc+4;
    if (op==7'h23) for (k=0;k<4;k=k+1) if (be[k]) dm[ad[5:2]][8*k+:8] <= b[8*(k-ad[1:0])+:8];
    out <= y ^ ld; end
endmodule
