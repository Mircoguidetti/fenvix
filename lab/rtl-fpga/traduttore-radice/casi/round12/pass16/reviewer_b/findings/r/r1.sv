module afifo #(parameter int W = 8, parameter int D = 8, localparam int A = $clog2(D)) (input logic wclk, wrst_n, rclk, rrst_n, wr, rd, input logic [W-1:0] din, output logic [W-1:0] dout, output logic full, empty, output logic [A:0] lvl);
  logic [W-1:0] mem [D]; logic [A:0] wb, wg, rb, rg; logic [A:0] wq1, wq2, rq1, rq2;
  function automatic logic [A:0] b2g(input logic [A:0] b); return b ^ (b >> 1); endfunction
  function automatic logic [A:0] g2b(input logic [A:0] g); for (int i = 0; i <= A; i++) g2b[i] = ^(g >> i); endfunction
  wire [A:0] wbn = wb + (A+1)'(wr & ~full), rbn = rb + (A+1)'(rd & ~empty);
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin {wb, wg, full} <= '0; {rq2, rq1} <= '0; end else begin wb <= wbn; wg <= b2g(wbn); {rq2, rq1} <= {rq1, rg}; full <= b2g(wbn) == {~rq2[A:A-1], rq2[A-2:0]}; if (wr && !full) mem[wb[A-1:0]] <= din; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin {rb, rg} <= '0; empty <= 1'b1; {wq2, wq1} <= '0; end else begin rb <= rbn; rg <= b2g(rbn); {wq2, wq1} <= {wq1, wg}; empty <= b2g(rbn) == wq2; end
  assign dout = mem[rb[A-1:0]]; assign lvl = wb - g2b(rq2);
endmodule
