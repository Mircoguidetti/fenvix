module sync2(input c, input d, output logic q); logic m; always_ff @(posedge c) {q, m} <= {m, d}; endmodule
module b4(input clk, clk2, rst_n, w, r, input [7:0] d, output logic [7:0] q, output full, empty, output logic [3:0] lvl);
 // CLK: clk=2,clk2=6@1
 logic [7:0] m[8]; logic [3:0] wb, wg, rb, rg; wire [3:0] wg_s, rg_s; 
 function automatic [3:0] g2b(input [3:0] g); g2b[3] = g[3]; for (int i=2;i>=0;i--) g2b[i] = g2b[i+1] ^ g[i]; endfunction
 for (genvar i=0;i<4;i++) begin sync2 a(clk2, wg[i], wg_s[i]); sync2 b(clk, rg[i], rg_s[i]); end
 wire [3:0] wn = wb + 4'(w & ~full), rn = rb + 4'(r & ~empty);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {wb, wg} <= 0; else begin wb <= wn; wg <= wn ^ (wn >> 1); end
 always_ff @(posedge clk2 or negedge rst_n) if (!rst_n) {rb, rg} <= 0; else begin rb <= rn; rg <= rn ^ (rn >> 1); end
 always_ff @(posedge clk) if (w & ~full) m[wb[2:0]] <= d; assign q = m[rb[2:0]];
 assign full = wg == {~rg_s[3:2], rg_s[1:0]}, empty = rg == wg_s; always_ff @(posedge clk) lvl <= wb - g2b(rg_s);
endmodule
