// ping-pong buffer w/ byte enables, registered output, two banks, width conversion
module dpram #(parameter D=32,W=64)(input clk, input we, input [$clog2(D)-1:0] wa, input [W/8-1:0] be, input [W-1:0] wd, input re, input [$clog2(D)-1:0] ra, output logic [W-1:0] rd);
 logic [W-1:0] m [D]; logic [W-1:0] r0; logic rq;
 always_ff @(posedge clk) begin if (we) for (int b=0;b<W/8;b++) if (be[b]) m[wa][b*8+:8] <= wd[b*8+:8]; if (re) r0<=m[ra]; rq<=re; if (rq) rd<=r0; end
endmodule
module dbuf(input clk, input rst, input wv, input [15:0] wd, input wl, output wrdy, output rrdy, input re, input rl, input [2:0] rs, output logic [7:0] q, output logic qv);
 logic wb, rb; logic [1:0] full; logic [6:0] wc; logic [4:0] ra; logic [2:0] r1,r2; logic v1,v2; logic [1:0][63:0] rd; logic b1,b2;
 assign wrdy=~full[wb]; assign rrdy=full[rb]; wire wen=wv&wrdy; wire ren=re&rrdy;
 for (genvar b=0;b<2;b++) dpram u(.clk,.we(wen & wb==b),.wa(wc[6:2]),.be(8'h3<<{wc[1:0],1'b0}),.wd({4{wd}}),.re(ren & rb==b),.ra,.rd(rd[b]));
 always_ff @(posedge clk) if (rst) begin wb<=0;rb<=0;full<=0;wc<=0;ra<=0;v1<=0;v2<=0;qv<=0; end else begin
  if (wen) begin wc<=wc+1; if (wl|&wc) begin wc<=0; full[wb]<=1; wb<=~wb; end end
  if (ren) begin ra<=ra+1; if (rl|&ra) begin ra<=0; full[rb]<=0; rb<=~rb; end end
  v1<=ren; v2<=v1; qv<=v2; end
 always_ff @(posedge clk) begin r1<=rs; r2<=r1; b1<=rb; b2<=b1; q<=rd[b2][r2*8+:8]; end
endmodule
