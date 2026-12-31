module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 always_ff @(posedge clk) unique if (en) q <= d; else if (we) q <= e; else q <= 0; always_ff @(posedge clk) priority if (a[0]) r <= 1; else if (a[1]) r <= 2;
endmodule
