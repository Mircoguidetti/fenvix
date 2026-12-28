module spi(input clk, rst_n, input cpol,cpha, input go, input [15:0] tx, input miso, output logic sclk, mosi, cs_n, output logic [15:0] rx, output logic busy);
  logic [4:0] c; logic [2:0] dv; logic [15:0] s; logic ph; localparam S_IDLE=2'd0,S_RUN=2'd1,S_END=2'd2; reg [1:0] st;
  always @(posedge clk, negedge rst_n) begin if(~rst_n) begin st<=S_IDLE; c<=0; dv<=0; s<=0; ph<=0; rx<=0; end else casez({st,go}) {S_IDLE,1'b1}: begin st<=S_RUN; s<=tx; c<=0; dv<=0; ph<=0; end {S_RUN,1'b?}: begin dv<=dv+1; if(&dv) begin ph<=~ph; if(ph==cpha) s<={s[14:0],miso}; if(ph) begin c<=c+1; if(c==15) st<=S_END; end end end {S_END,1'bz}: begin rx<=s; st<=S_IDLE; end default: st<=st; endcase end
  assign sclk=(st==S_RUN)?ph^cpol:cpol, mosi=s[15], cs_n=st!=S_RUN, busy=|st;
endmodule
