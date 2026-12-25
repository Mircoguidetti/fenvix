module ga3(input clk, input rst, input [7:0] d, output logic [7:0] q, output logic div2, output logic [3:0] c3);
 always_ff @(posedge clk or posedge rst) if (rst) div2 <= 0; else div2 <= ~div2; always_ff @(posedge div2 or posedge rst) if (rst) q <= 0; else q <= q + d; wire g = div2 & ~clk; always_ff @(negedge g) c3 <= c3 + 1;
endmodule
