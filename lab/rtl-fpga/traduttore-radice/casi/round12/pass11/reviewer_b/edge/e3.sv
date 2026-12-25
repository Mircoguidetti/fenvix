// top=t clocks=clk=2
module t(input clk, rst, input [7:0] d, input we, input [2:0] wa, ra, output logic [7:0] q, output logic [7:0] sr, output logic [15:0] h, output logic [3:0] pw, output logic [31:0] lf, output logic [7:0] gray);
 reg [7:0] m [7:0]; integer i; initial begin for (i=0;i<8;i=i+1) m[i]=i*3; sr=8'h80; lf=32'd1; end
 always @(posedge clk) begin if (we) m[wa]=d; q=m[ra]; end  // write-first ram with blocking
 always @(posedge clk) begin: blk reg fb; fb=sr[7]^sr[5]^sr[4]^sr[3]; sr<={sr[6:0],fb}; end
 reg [15:0] cnt=0; always @(posedge clk) if (rst) cnt<=0; else cnt<=cnt+16'd1; assign h = {cnt[0+:4], cnt[15-:4], cnt[7:0]};
 always @(posedge clk) begin lf <= lf[0] ? (lf>>1)^32'hA3000000 : lf>>1; end
 always @* begin pw=0; if (cnt[3:0]<d[3:0]) pw[0]=1; pw[1]=~pw[0]; pw[2]=^{pw[1:0],cnt[4]}; pw[3]=&pw[2:0]; end
 always @(posedge clk or posedge rst) if (rst) gray<=0; else gray <= (cnt[7:0]+1'b1) ^ ((cnt[7:0]+1'b1)>>1);
endmodule
