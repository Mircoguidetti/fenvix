module d3(input clka, clkb, rst_n, input [7:0] d, output logic [7:0] q, r);
  logic dv; always_ff @(posedge clka or negedge rst_n) if (!rst_n) dv <= 0; else dv <= ~dv; wire g = dv & ~clka; 
  always_ff @(posedge g or negedge rst_n) if (!rst_n) q <= 0; else q <= d; always_ff @(posedge clkb) r <= q + d;
endmodule
