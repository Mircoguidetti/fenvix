module pa5(input clk, input push, pop, input [3:0] thr, input [63:0] d, output logic [63:0] q, output logic [4:0] n);
 typedef struct packed { logic v; logic [5:0] age; logic [63:0] d; logic [7:0] tag; } e_t; e_t [31:0] rob, nx; always_comb begin nx = rob; n = 0; q = 0; for (int i=0;i<32;i++) begin if (nx[i].v) begin nx[i].age = nx[i].age + 1; n = n + 1; end end if (push) for (int i=0;i<32;i++) if (!nx[i].v) begin nx[i] = '{v:1, age:0, d:d, tag:d[7:0]}; break; end if (pop) for (int i=31;i>=0;i--) if (nx[i].v && nx[i].age > thr) begin q = nx[i].d; nx[i].v = 0; end end
 always_ff @(posedge clk) rob <= nx;
endmodule
