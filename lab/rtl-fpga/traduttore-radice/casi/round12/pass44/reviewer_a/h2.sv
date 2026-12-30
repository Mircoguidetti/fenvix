// async fifo with gray pointers, clock gate, reset synchroniser
module cg(input clk, en, te, output g); logic l; always_latch if (!clk) l = en|te; assign g = clk & l; endmodule
module h2 #(parameter W=8, D=8)(input wc, rc, rst_n, te, input wv, input [W-1:0] wd, output wr, input rr, output rv, output [W-1:0] rd, output logic [7:0] act);
 localparam A=$clog2(D); logic [W-1:0] m [D]; logic [A:0] wb, wg, rb, rg, wg1, wg2, rg1, rg2; logic [1:0] rs; wire rrst = rs[1]; wire gc;
 function automatic logic [A:0] b2g(input logic [A:0] x); return x ^ (x>>1); endfunction
 function automatic logic [A:0] g2b(input logic [A:0] x); for (int i=0;i<=A;i++) g2b[i] = ^(x>>i); endfunction
 always_ff @(posedge rc or negedge rst_n) if(!rst_n) rs<=0; else rs<={rs[0],1'b1};
 cg u(wc, wv&wr, te, gc);
 always_ff @(posedge gc) if (wv&&wr) m[wb[A-1:0]] <= wd;
 always_ff @(posedge gc or negedge rst_n) if(!rst_n) begin wb<=0; wg<=0; end else if (wv&&wr) begin wb<=wb+1; wg<=b2g(wb+1); end
 always_ff @(posedge wc or negedge rst_n) if(!rst_n) {rg2,rg1}<='0; else {rg2,rg1}<={rg1,rg};
 always_ff @(posedge rc or negedge rrst) if(!rrst) begin {wg2,wg1}<='0; rb<=0; rg<=0; act<=0; end else begin {wg2,wg1}<={wg1,wg}; if (rv&&rr) begin rb<=rb+1; rg<=b2g(rb+1); end act <= act + 8'(g2b(wg2)-rb); end
 assign wr = wg != {~rg2[A:A-1], rg2[A-2:0]}; assign rv = wg2!=rg; assign rd = m[rb[A-1:0]];
endmodule
