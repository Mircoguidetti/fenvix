module gray #(parameter A=3)(input logic [A:0] b, output logic [A:0] g); assign g = b ^ (b >> 1); endmodule
module t #(parameter W=8, A=3)(input clk, wclk, rst_n, input we, re, input [W-1:0] d, output logic [W-1:0] q, output logic full, empty, output logic [A:0] lvl);
 logic [W-1:0] mem [1<<A]; logic [A:0] wb, rb, wg, rg, wbn, rbn, wgn, rgn; (* async_reg = "true" *) logic [A:0] wg1, wg2, rg1, rg2;
 assign wbn = wb + (A+1)'(we & ~full); assign rbn = rb + (A+1)'(re & ~empty);
 gray #(A) g0(wbn, wgn); gray #(A) g1(.b(rbn), .g(rgn));
 always_ff @(posedge wclk or negedge rst_n) if (!rst_n) begin wb<='0; wg<='0; full<=0; {rg2,rg1} <= '0; end
  else begin wb<=wbn; wg<=wgn; full <= wgn == {~rg2[A:A-1], rg2[A-2:0]}; {rg2,rg1} <= {rg1,rg}; end
 always_ff @(posedge wclk) if (we & ~full) mem[wb[A-1:0]] <= d;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rb<='0; rg<='0; empty<=1; {wg2,wg1} <= '0; end
  else begin rb<=rbn; rg<=rgn; empty <= rgn == wg2; {wg2,wg1} <= {wg1,wg}; end
 assign q = mem[rb[A-1:0]];
 function automatic logic [A:0] bin(input logic [A:0] g); bin[A] = g[A]; for (int i=A-1;i>=0;i--) bin[i] = bin[i+1]^g[i]; endfunction
 assign lvl = bin(wg2) - rb;
endmodule
