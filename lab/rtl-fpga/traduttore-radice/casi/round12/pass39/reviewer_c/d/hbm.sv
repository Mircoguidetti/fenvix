// memory controller piece: bank fsm array via generate, timers, sr refresh, cmd mux with casez, ddr output
module hbm(input clk, input rst, input rq, input [1:0] ba, input [7:0] row, input we, output logic ack, output logic [3:0] cmd, output logic [7:0] ad, output wire [7:0] dq, input [15:0] wd);
 logic [7:0] or_ [4]; logic [3:0] op; logic [3:0][3:0] t; logic [9:0] rf; logic rp; logic [15:0] wq; logic [7:0] n;
 wire hit = op[ba] && or_[ba]==row;
 always_ff @(posedge clk) begin cmd<=4'b0111; ack<=0; ad<=row;
  if (rst) begin op<=0; t<='0; rf<=0; rp<=0; end else begin
   for (int i=0;i<4;i++) if (|t[i]) t[i]<=t[i]-1; rf<=rf+1; if (&rf) rp<=1;
   casez ({rp,rq,hit,op[ba],t[ba]==0})
    5'b1???1: begin if (|op) begin cmd<=4'b0010; op<=0; t[ba]<=3; end else begin cmd<=4'b0001; rp<=0; t<={4{4'd9}}; end end
    5'b011?1: begin cmd<=we?4'b0100:4'b0101; ack<=1; t[ba]<=2; end
    5'b01011: begin cmd<=4'b0010; op[ba]<=0; t[ba]<=3; end
    5'b01001: begin cmd<=4'b0011; op[ba]<=1; or_[ba]<=row; t[ba]<=4; end
    default:; endcase end end
 always_ff @(posedge clk) wq<=wd; always_ff @(negedge clk) n<=wq[15:8]; assign dq = clk ? wq[7:0] : n;
endmodule
