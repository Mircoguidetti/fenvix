module afifo #(parameter int W=8, A=2) (input logic wclk, wrst_n, winc, input logic [W-1:0] wdata, output logic wfull, input logic rclk, rrst_n, rinc, output logic [W-1:0] rdata, output logic rempty);
  logic [W-1:0] mem [1<<A]; logic [A:0] wbin, rbin, wg, rg; (* ASYNC_REG="TRUE" *) logic [A:0] w1, w2, r1, r2;
  wire [A:0] wbn = wbin + (winc & ~wfull); wire [A:0] rbn = rbin + (rinc & ~rempty);
  wire [A:0] wgn = (wbn>>1)^wbn; wire [A:0] rgn = (rbn>>1)^rbn;
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wbin<='0; wg<='0; w1<='0; w2<='0; wfull<=0; end else begin wbin<=wbn; wg<=wgn; {w2,w1}<={w1,rg}; wfull <= wgn == {~w2[A:A-1], w2[A-2:0]}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rbin<='0; rg<='0; r1<='0; r2<='0; rempty<=1; end else begin rbin<=rbn; rg<=rgn; {r2,r1}<={r1,wg}; rempty <= rgn == r2; end
  always_ff @(posedge wclk) if (winc & ~wfull) mem[wbin[A-1:0]] <= wdata;
  assign rdata = mem[rbin[A-1:0]];
endmodule
