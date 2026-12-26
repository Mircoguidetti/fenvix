module uart #(parameter CLKS=13, DB=8, PAR=1)(input clk, input rst_n, input rx, input [DB-1:0] txd, input txv, output logic txr, output logic tx, output logic [DB-1:0] rxd, output logic rxv, output logic perr);
 typedef enum logic [2:0] {IDLE, START, DATA, PARITY, STOP} st_t;
 st_t ts, rs; logic [$clog2(CLKS)-1:0] tc, rc; logic [$clog2(DB)-1:0] tb, rb; logic [DB-1:0] tsh, rsh; logic [2:0] sy;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) sy<='1; else sy<={sy[1:0],rx};
 always_ff @(posedge clk or negedge rst_n) begin if(!rst_n) begin ts<=IDLE; tc<=0; tb<=0; tsh<=0; tx<=1; end else begin
   unique case(ts) IDLE: begin tx<=1; if(txv) begin tsh<=txd; ts<=START; tc<=0; end end
    START: begin tx<=0; if(tc==CLKS-1) begin tc<=0; ts<=DATA; tb<=0; end else tc<=tc+1; end
    DATA: begin tx<=tsh[tb]; if(tc==CLKS-1) begin tc<=0; if(tb==DB-1) ts<= PAR? PARITY:STOP; else tb<=tb+1; end else tc<=tc+1; end
    PARITY: begin tx<=^tsh; if(tc==CLKS-1) begin tc<=0; ts<=STOP; end else tc<=tc+1; end
    STOP: begin tx<=1; if(tc==CLKS-1) begin tc<=0; ts<=IDLE; end else tc<=tc+1; end
    default: ts<=IDLE; endcase end end
 assign txr = ts==IDLE;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin rs<=IDLE; rc<=0; rb<=0; rsh<=0; rxv<=0; rxd<=0; perr<=0; end else begin rxv<=0;
   case(rs) IDLE: if(!sy[2]) begin rs<=START; rc<=0; end
    START: if(rc==CLKS/2) begin rc<=0; rb<=0; rs<= sy[2]?IDLE:DATA; end else rc<=rc+1'b1;
    DATA: if(rc==CLKS-1) begin rc<=0; rsh<={sy[2],rsh[DB-1:1]}; if(rb==DB-1) rs<=PAR?PARITY:STOP; else rb<=rb+1'b1; end else rc<=rc+1'b1;
    PARITY: if(rc==CLKS-1) begin rc<=0; perr<= sy[2]!=^rsh; rs<=STOP; end else rc<=rc+1'b1;
    STOP: if(rc==CLKS-1) begin rc<=0; rxd<=rsh; rxv<=sy[2]; rs<=IDLE; end else rc<=rc+1'b1;
    default: rs<=IDLE; endcase end
endmodule
