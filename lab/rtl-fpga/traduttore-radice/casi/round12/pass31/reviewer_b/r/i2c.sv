module i2c(input clk, input rst_n, input scl_i, input sda_i, output logic sda_oe, output logic [7:0] rx, output logic rxv, input [7:0] tx, output logic [2:0] stt); localparam [6:0] ADDR=7'h42;
 logic [2:0] sc, sd; wire scl=sc[2], sda=sd[2]; wire up=sc[2:1]==2'b01, dn=sc[2:1]==2'b10; wire start=scl&&sc[1]&&sd[2]&&!sd[1]; wire stop=scl&&sc[1]&&!sd[2]&&sd[1];
 typedef enum logic [2:0] {IDLE,AD,ACK,WR,WACK,RD,RACK} s_e; s_e s,nx; logic [3:0] n; logic [7:0] sh;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) {sc,sd}<='1; else begin sc<={sc[1:0],scl_i}; sd<={sd[1:0],sda_i}; end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin s<=IDLE; n<=0; sh<=0; rx<=0; rxv<=0; sda_oe<=0; end else begin rxv<=0;
  if(start) begin s<=AD; n<=0; sda_oe<=0; end else if(stop) begin s<=IDLE; sda_oe<=0; end else unique0 case(s)
   AD: begin if(up) begin sh<={sh[6:0],sda}; n<=n+1; end if(dn && n==8) begin if(sh[7:1]==ADDR) begin s<=ACK; sda_oe<=1; end else s<=IDLE; end end
   ACK: if(dn) begin n<=0; if(sh[0]) begin s<=RD; sh<=tx; sda_oe<=~tx[7]; end else begin s<=WR; sda_oe<=0; end end
   WR: begin if(up) begin sh<={sh[6:0],sda}; n<=n+1; end if(dn&&n==8) begin rx<=sh; rxv<=1; s<=WACK; sda_oe<=1; end end
   WACK: if(dn) begin sda_oe<=0; n<=0; s<=WR; end
   RD: if(dn) begin n<=n+1; if(n==7) begin s<=RACK; sda_oe<=0; end else begin sda_oe<=~sh[6]; sh<=sh<<1; end end
   RACK: begin if(up && sda) s<=IDLE; if(dn) begin s<=RD; n<=0; sh<=tx; sda_oe<=~tx[7]; end end endcase end
 assign stt=s;
endmodule
