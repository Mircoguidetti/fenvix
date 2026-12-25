module fb3(input clk, arst, srst, input [7:0] d, output logic [7:0] q, p, output logic e);
 always_ff @(posedge clk, negedge arst) if (!arst) q <= 8'h55; else if (srst) q <= 0; else q <= d; always_ff @(posedge clk, posedge arst) if (arst) p <= d; else p <= q; always @(edge clk) e <= ~e;
endmodule
