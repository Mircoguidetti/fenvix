module r5(input clk, input rst_n, input clr, input [15:0] key, input [7:0] d, output logic [7:0] q, output logic [7:0] z);
 // soft reset: a command makes a one-clock pulse, registered, that resets the block
 logic srst; always_ff @(posedge clk or negedge rst_n) if (!rst_n) srst <= 0; else srst <= clr;
 always_ff @(posedge clk or posedge srst) if (srst) q <= 8'hff; else q <= q + d;
 always_ff @(posedge clk) if (key == 16'ha5c3) z <= q;
endmodule
