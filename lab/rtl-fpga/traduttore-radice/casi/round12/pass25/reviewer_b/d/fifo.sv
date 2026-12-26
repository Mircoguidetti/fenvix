module sync2 #(parameter W = 4)(input clk, rst_n, input [W-1:0] d, output logic [W-1:0] q);
  (* async_reg = "true" *) logic [W-1:0] m;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {q, m} <= '0; else {q, m} <= {m, d};
endmodule
module afifo #(parameter W = 8, D = 8, localparam A = $clog2(D))(input wclk, wrst_n, we, input [W-1:0] wd, output logic full, input rclk, rrst_n, re, output [W-1:0] rd, output logic empty);
  logic [W-1:0] mem [D]; logic [A:0] wb, wg, rb, rg, wg2, rg2;
  function automatic logic [A:0] g(input logic [A:0] b); return b ^ (b >> 1); endfunction
  wire [A:0] wbn = wb + (A+1)'(we & ~full), rbn = rb + (A+1)'(re & ~empty);
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wb <= 0; wg <= 0; full <= 0; end
    else begin wb <= wbn; wg <= g(wbn); full <= g(wbn) == {~rg2[A:A-1], rg2[A-2:0]}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rb <= 0; rg <= 0; empty <= 1; end
    else begin rb <= rbn; rg <= g(rbn); empty <= g(rbn) == wg2; end
  always_ff @(posedge wclk) if (we && !full) mem[wb[A-1:0]] <= wd;
  assign rd = mem[rb[A-1:0]];
  sync2 #(A+1) s1(rclk, rrst_n, wg, wg2); sync2 #(A+1) s2(wclk, wrst_n, rg, rg2);
endmodule
module top(input wclk, rclk, rst_n, we, re, input [7:0] wd, output [7:0] rd, output full, empty);
  afifo u(wclk, rst_n, we, wd, full, rclk, rst_n, re, rd, empty);
endmodule
