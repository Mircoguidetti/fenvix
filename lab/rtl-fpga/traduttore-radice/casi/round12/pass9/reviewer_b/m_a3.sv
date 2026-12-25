module t(input clk, input set_n, clr_n, d, input [7:0] ld, input al, output logic q, output logic [7:0] c, output logic [3:0] e);
  always_ff @(posedge clk or negedge set_n or negedge clr_n) if (!clr_n) q <= 0; else if (!set_n) q <= 1; else q <= d;
  always_ff @(posedge clk or posedge al) if (al) c <= ld; else c <= c + 1;
  always_ff @(posedge clk or negedge clr_n) if (!clr_n) e <= '0; else {e[0], e[3:1]} <= {^c, e[0], c[1:0] ^ {q, d}};
endmodule
