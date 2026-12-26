module x11(input clk, rst, input [7:0] a, b, output logic [7:0] q, r, s);
always_ff @(posedge clk or posedge rst) if (rst) q <= b; else q <= q + a; 
always_latch if (rst) r <= a; always_latch if (!rst & clk) s = r;
endmodule
