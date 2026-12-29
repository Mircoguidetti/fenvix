// softmax-ish: LUT exp from initial/function table, accum, sequential divide
module softm(input clk, input rst, input start, input logic signed [7:0] x, input xv, output logic [15:0] y, output logic yv, output logic [2:0] st);
  localparam int N=8;
  function automatic logic [15:0] ef(int i); logic [31:0] t; t=32'd65535; for (int k=0;k<i;k++) t=(t*32'd61)>>6; return t[15:0]; endfunction
  logic [15:0] rom [0:127]; initial for (int i=0;i<128;i++) rom[i]=ef(i);
  logic [15:0] e [0:N-1]; logic [18:0] sum; logic [2:0] wp, rp; logic signed [7:0] mx; logic [15:0] eq; logic ev; logic [34:0] rem; logic [4:0] cnt; logic [15:0] quo;
  enum logic [2:0] {IDLE,LOAD,DIV,NEXT,DONE} s; assign st=s;
  wire [6:0] ad = (mx - x) > 127 ? 7'd127 : 7'(mx-x);
  always_ff @(posedge clk) begin eq <= rom[ad]; ev <= xv & (s==LOAD); end
  always_ff @(posedge clk) if (rst) begin s<=IDLE; yv<=0; wp<=0; rp<=0; sum<=0; mx<=8'sd100; end else begin yv<=0;
    case (s) IDLE: if (start) begin s<=LOAD; sum<=0; wp<=0; mx<=x; end
     LOAD: if (ev) begin e[wp]<=eq; sum<=sum+eq; wp<=wp+1; if (wp==N-1) begin s<=DIV; rp<=0; cnt<=0; rem<={19'b0,e[0]}; quo<=0; end end
     DIV: begin if ({rem,1'b0} >= sum) begin rem <= {rem,1'b0}-sum; quo<={quo,1'b1}; end else begin rem<=rem<<1; quo<=quo<<1; end cnt<=cnt+1; if (cnt==15) s<=NEXT; end
     NEXT: begin y<=quo; yv<=1; rp<=rp+1; rem<=e[rp+3'd1]; cnt<=0; s<= rp==N-1?DONE:DIV; end
     default: s<=IDLE; endcase end
endmodule
