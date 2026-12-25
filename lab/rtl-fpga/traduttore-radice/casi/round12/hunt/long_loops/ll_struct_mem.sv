module ll_struct_mem(input clk, input [99:0] x, input [6:0] a, output logic [8:0] q);
  typedef struct packed {logic v; logic [7:0] d;} e_t; e_t m [0:99];
  always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin m[i].v <= x[i]; if (m[i].v) m[i].d <= m[i].d + 8'(i); end q <= a < 100 ? m[a] : 0; end
endmodule
