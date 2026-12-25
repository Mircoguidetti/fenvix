// top=uart clocks=clk=2
`define FF(q,d,r) always_ff @(posedge clk or negedge rst_ni) if (!rst_ni) q <= r; else q <= d;
module uart #(parameter int DIV=4, parameter bit PARITY=1)(input clk, rst_ni, input [7:0] tx_d, input tx_v, output tx_r, output logic txd, input rxd, output logic [7:0] rx_d, output logic rx_v, perr, ferr, input loop);
 typedef enum logic [2:0] {IDLE=3'b001, START=3'b010, DATA=3'b011, PAR=3'b100, STOP=3'b101} st_e;
 st_e ts, tsn, rs, rsn; logic [$clog2(DIV)-1:0] tc, tcn, rc, rcn; logic [2:0] tb, tbn, rb, rbn; logic [7:0] tsh, tshn, rsh, rshn; logic par, parn, perrn, ferrn, rxvn;
 wire tick = tc == DIV-1; wire rtick = rc == DIV-1; wire rin = loop ? txd : rxd; assign tx_r = ts==IDLE;
 always_comb begin tsn=ts; tcn=tick?'0:tc+1'b1; tbn=tb; tshn=tsh; txd=1'b1;
  unique case (ts) IDLE: begin tcn='0; if (tx_v) begin tsn=START; tshn=tx_d; end end START: begin txd=0; if (tick) begin tsn=DATA; tbn=0; end end
   DATA: begin txd=tsh[0]; if (tick) begin tshn={tsh[0],tsh[7:1]}; tbn=tb+1; if (&tb) tsn = PARITY ? PAR : STOP; end end PAR: begin txd=^tsh; if (tick) tsn=STOP; end STOP: if (tick) tsn=IDLE; default: tsn=IDLE; endcase end
 always_comb begin rsn=rs; rcn=rtick?'0:rc+1'b1; rbn=rb; rshn=rsh; parn=par; rxvn=0; perrn=perr; ferrn=ferr;
  case (rs) IDLE: begin rcn='0; if (!rin) rsn=START; end START: if (rc==DIV/2-1) begin rcn='0; rsn= rin?IDLE:DATA; rbn='0; parn=0; end
   DATA: if (rtick) begin rshn={rin,rsh[7:1]}; parn=par^rin; rbn++; if (rb==7) rsn=st_e'(PARITY?PAR:STOP); end PAR: if (rtick) begin perrn = par!=rin; rsn=STOP; end STOP: if (rtick) begin ferrn=!rin; rxvn=rin; rsn=IDLE; end default: rsn=IDLE; endcase end
 `FF(ts,tsn,IDLE) `FF(tc,tcn,'0) `FF(tb,tbn,'0) `FF(tsh,tshn,'0) `FF(rs,rsn,IDLE) `FF(rc,rcn,'0) `FF(rb,rbn,'0) `FF(rsh,rshn,'0) `FF(par,parn,'0) `FF(perr,perrn,'0) `FF(ferr,ferrn,'0) `FF(rx_v,rxvn,'0)
 assign rx_d=rsh;
endmodule
