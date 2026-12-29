module r6(input clk, input rst_n, input clr, input wr, input [11:0] wa, input [31:0] d, input [11:0] ra, output logic [31:0] q, output logic [15:0] cnt, output logic [15:0] snap);
 // a counter with a soft reset, and a register of the bus that keeps a copy of it
 logic srst; always_ff @(posedge clk or negedge rst_n) if (!rst_n) srst <= 0; else srst <= wr && wa == 12'h004 && d[0];
 always_ff @(posedge clk or posedge srst) if (srst) cnt <= 0; else cnt <= cnt + 1;
 always_ff @(posedge clk) if (wr && wa == 12'h008) snap <= cnt;
 always_ff @(posedge clk) q <= ra == 12'h010 ? 32'(cnt) : ra == 12'h014 ? 32'(snap) : 0;
endmodule
