module d5(input clka, clkb, rst_n, tm, input [7:0] d, output logic [7:0] q, r);
  wire arst_n = tm ? rst_n : (rst_n & ~(d[7] & clka & ~clka)); 
  always_ff @(posedge clka or negedge arst_n) if (!arst_n) q <= 0; else q <= d; always_ff @(posedge clkb) r <= q + d;
endmodule
