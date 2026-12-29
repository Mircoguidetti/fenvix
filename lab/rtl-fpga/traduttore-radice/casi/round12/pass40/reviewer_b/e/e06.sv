// memory with write-through bypass, parity, scrub FSM, mem of struct
module e06(input clk, rst_n, input we, re, input [7:0] wa, ra, input [31:0] d, output logic [31:0] q, output logic v, pe, input inj);
 typedef struct packed {logic [3:0] p; logic [31:0] d;} w_t; w_t m [256]; w_t rq; logic byp; w_t bd; function automatic logic [3:0] par(input [31:0] x); for (int i=0;i<4;i++) par[i]=^x[i*8+:8]; endfunction
 w_t wdat; assign wdat='{p:par(d)^{3'b0,inj},d:d}; typedef enum {I,RUN,DONE} s_t; s_t s; logic [7:0] sa; wire iw = s==RUN; wire wen=iw|we; wire [7:0] wad=iw?sa:wa;
 always_ff @(posedge clk) begin if (wen) m[wad]<=iw?'0:wdat; if (re) rq<=m[ra]; byp<=re&&wen&&wad==ra; bd<=iw?'0:wdat; end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin s<=I; sa<=0; v<=0; end else begin v<=re&&s==DONE; case(s) I: s<=RUN; RUN: begin sa<=sa+1; if (&sa) s<=DONE; end default:; endcase end
 wire w_t o = byp?bd:rq; assign q=o.d; assign pe=v&&(par(o.d)!=o.p);
endmodule
