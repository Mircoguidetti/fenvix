// top d3_top
// top d3_alu
// classic verilog
`timescale 1ns/1ps
`define ALU_W 24
`define LANE(i) ((i)*`ALU_W) +: `ALU_W
module d3_alu(clk,op,a,b,y,z,c); parameter W=`ALU_W; input clk; input [3:0] op; input [W-1:0] a,b; output [W-1:0] y; output z; output c; reg [W-1:0] y; reg c; wire [W-1:0] sh; wire [4:0] n=b[4:0];
 wire [W-1:0] s0=n[0]?{a[W-1]&op[0],a[W-1:1]}:a; wire [W-1:0] s1=n[1]?{{2{a[W-1]&op[0]}},s0[W-1:2]}:s0; wire [W-1:0] s2=n[2]?{{4{a[W-1]&op[0]}},s1[W-1:4]}:s1; wire [W-1:0] s3=n[3]?{{8{a[W-1]&op[0]}},s2[W-1:8]}:s2; assign sh=n[4]?{{16{a[W-1]&op[0]}},s3[W-1:16]}:s3;
 assign z=~|y; reg [W-1:0] t; reg k;
 task addsub; input sub; input [W-1:0] p,q; output [W-1:0] r; output co; reg [W:0] tt; begin tt={1'b0,p}+{1'b0,q^{W{sub}}}+sub; r=tt[W-1:0]; co=tt[W]; end endtask
 always @(posedge clk) begin casex (op) 4'b000x: begin addsub(op[0],a,b,t,k); y<=t; c<=k; end 4'b001x: y<=sh; 4'b01xx: y<=op[1]?(op[0]?a&b:a|b):(op[0]?a^b:~(a^b)); 4'b1000: y<=($signed(a)<$signed(b)); 4'b1001: y<=a<b; 4'b101?: y<= a*b >> (op[0]?W/2:0); default: begin y<={W{1'b0}}; c<=1'b0; end endcase end endmodule
module d3_ram(clk,we,a,d,q); parameter AW=4,DW=8,INIT=0; input clk,we; input [AW-1:0] a; input [DW-1:0] d; output [DW-1:0] q; reg [DW-1:0] m[0:(1<<AW)-1]; reg [AW-1:0] ar; integer i; initial for (i=0;i<(1<<AW);i=i+1) m[i]=INIT; always @(posedge clk) begin if (we) m[a]<=d; ar<=a; end assign q=m[ar]; endmodule
module d3_top(input clk, rst, input [3:0] op, input [`ALU_W*4-1:0] a, input [47:0] b, input [3:0] ad, input we, output [`ALU_W*4-1:0] y, output [3:0] z,c, output [`ALU_W-1:0] rq, output reg [7:0] sig);
 wire [`ALU_W-1:0] bb = b[ad[2:0]*4 +: `ALU_W]; genvar g; generate for (g=0; g<4; g=g+1) begin : ln if (g%2==0) begin : e d3_alu u(clk,op,a[`LANE(g)],bb,y[`LANE(g)],z[g],c[g]); end else begin : o d3_alu u(.clk(clk),.op(op^4'b0001),.a(a[`LANE(g)]),.b(~bb),.y(y[`LANE(g)]),.z(z[g]),.c(c[g])); end end endgenerate
 d3_ram r(clk,we,ad,y[`LANE(2)],rq); defparam r.DW=`ALU_W; defparam r.INIT=0;
 always @(posedge clk or posedge rst) begin : crc reg [7:0] x; integer k; if (rst) sig<=8'h00; else begin x=sig^ln[0].e.u.y[7:0]^ln[3].o.u.sh[15:8]; for (k=0;k<8;k=k+1) x=x[7]?(x<<1)^8'h07:x<<1; sig<=x; end end
endmodule
