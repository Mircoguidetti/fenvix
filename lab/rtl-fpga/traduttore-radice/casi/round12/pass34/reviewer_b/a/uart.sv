module t #(parameter DIV=5)(input logic clk, rst_n, start, rx, input logic [7:0] din, output logic tx, busy, output logic [7:0] dout, output logic dv, ferr);
 typedef enum {IDLE, START, DATA, PAR, STOP} st_t; st_t s, n; logic [$clog2(DIV)-1:0] c; logic [2:0] b; logic [7:0] sh; logic p; wire tick = c == DIV-1;
 always_comb begin n = s; tx = 1; case (s) IDLE: if (start) n = s.next(); START: begin tx = 0; if (tick) n = DATA; end DATA: begin tx = sh[0]; if (tick && &b) n = PAR; end PAR: begin tx = p; if (tick) n = STOP; end STOP: if (tick) n = s.first(); endcase end
 always_ff @(posedge clk, negedge rst_n) if (~rst_n) begin s<=IDLE; c<=0; b<=0; sh<=0; p<=0; end else begin s<=n; c <= (s==IDLE||tick) ? '0 : c+1'b1; if (s==IDLE && start) begin sh<=din; p <= ^din; b<=0; end else if (s==DATA && tick) begin sh <= sh>>1; b<=b+1; end end
 assign busy = s != IDLE;
 logic [1:0] rs; logic [6:0] rc; logic act; logic [9:0] rsh; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rs<='1; rc<=0; act<=0; rsh<='1; dv<=0; dout<=0; ferr<=0; end else begin rs <= {rs[0],rx}; dv<=0; if (!act) begin if (rs==2'b10) begin act<=1; rc<=DIV/2; end end else if (rc % DIV == DIV-1) begin rsh <= {rs[1],rsh[9:1]}; rc<=rc+1; if (rc / DIV == 9) begin act<=0; {ferr,dout} <= {~rs[1], rsh[9:2]}; dv<=rs[1]; end end else rc<=rc+1; end
endmodule
