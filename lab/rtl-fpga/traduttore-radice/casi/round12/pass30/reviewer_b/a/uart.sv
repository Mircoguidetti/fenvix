// t - clk=2
`timescale 1ns/1ps
module t(input clk, rst, input tx_start, input [7:0] din, output reg tx, output reg busy, output reg [7:0] rx, output reg rxv);
 localparam DIV=5; localparam [2:0] S0=0,S1=1,S2=2,S3=3; reg [2:0] st, rst_st; reg [$clog2(DIV)-1:0] c, rc; reg [2:0] n, rn; reg [7:0] sh, rs;
 always @(posedge clk) if(rst) begin st<=S0; tx<=1; busy<=0; c<=0; n<=0; end else case(st) S0: begin tx<=1; if(tx_start) begin sh<=din; busy<=1; st<=S1; c<=0; end end
  S1: begin tx<=0; if(c==DIV-1) begin c<=0; st<=S2; n<=0; end else c<=c+1; end S2: begin tx<=sh[0]; if(c==DIV-1) begin c<=0; sh<={1'b0,sh[7:1]}; if(&n) st<=S3; else n<=n+1; end else c<=c+1; end
  S3: begin tx<=1; if(c==DIV-1) begin st<=S0; busy<=0; end else c<=c+1; end default: st<=S0; endcase
 always @(posedge clk) begin rxv<=0; if(rst) begin rst_st<=S0; rc<=0; rn<=0; end else case(rst_st) S0: if(!tx) begin rst_st<=S1; rc<=0; end S1: if(rc==DIV/2) begin rc<=0; rn<=0; rst_st<=S2; end else rc<=rc+1; S2: if(rc==DIV-1) begin rc<=0; rs[rn]<=tx; if(rn==7) rst_st<=S3; else rn<=rn+1; end else rc<=rc+1; S3: if(rc==DIV-1) begin rst_st<=S0; if(tx) begin rx<=rs; rxv<=1; end end else rc<=rc+1; endcase end
endmodule
