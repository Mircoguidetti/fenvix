module r7(input clk, input rst_n, input clr, input [15:0] x, y, output logic [7:0] q);
 logic srst; always_ff @(posedge clk or negedge rst_n) if (!rst_n) srst <= 0; else srst <= clr;
 always_ff @(posedge clk or posedge srst) if (srst) q <= 8'hff; else if (32'(x) * y == 32'h9c41) q <= q + 3; else q <= q + 1;
endmodule
