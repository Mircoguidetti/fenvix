module pingpong(input logic clk,rst, input logic wv, input logic [15:0] wd, output logic wr, input logic rr, output logic rv, output logic [15:0] rd);
 logic [15:0] buf_ [2][8]; logic wb,rb; logic [2:0] wa,ra; logic [1:0] full;
 assign wr=!full[wb]; assign rv=full[rb]; assign rd=buf_[rb][ra];
 always_ff @(posedge clk) begin
  if (rst) begin wb<=0; rb<=0; wa<=0; ra<=0; full<=0; end else begin
   if (wv&&wr) begin buf_[wb][wa]<=wd; wa<=wa+1; if (&wa) begin full[wb]<=1; wb<=!wb; end end
   if (rv&&rr) begin ra<=ra+1; if (&ra) begin full[rb]<=0; rb<=!rb; end end end end
endmodule
