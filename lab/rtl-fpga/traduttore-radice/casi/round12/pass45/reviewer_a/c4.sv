// async fifo, gray, two clocks
module c4(input wclk, rclk, rst_n, input we, re, input [7:0] d, output logic [7:0] q, output full, empty, output logic [3:0] cnt);
 logic [7:0] m [8]; logic [3:0] wb, wg, rb, rg, wg1, wg2, rg1, rg2; function automatic [3:0] g2b(input [3:0] g); for (int i = 0; i < 4; i++) g2b[i] = ^(g >> i); endfunction
 function automatic [3:0] b2g(input [3:0] b); return b ^ (b >> 1); endfunction
 assign full = wg == {~rg2[3:2], rg2[1:0]}, empty = rg == wg2;
 always_ff @(posedge wclk or negedge rst_n) if (!rst_n) begin {wb, wg, rg1, rg2} <= 0; end else begin {rg2, rg1} <= {rg1, rg}; if (we && !full) begin m[wb[2:0]] <= d; wb <= wb + 1; wg <= b2g(wb + 4'd1); end cnt <= wb - g2b(rg2); end
 always_ff @(posedge rclk or negedge rst_n) if (!rst_n) begin {rb, rg, wg1, wg2} <= 0; end else begin {wg2, wg1} <= {wg1, wg}; if (re && !empty) begin q <= m[rb[2:0]]; rb <= rb + 1; rg <= b2g(rb + 4'd1); end end
endmodule
