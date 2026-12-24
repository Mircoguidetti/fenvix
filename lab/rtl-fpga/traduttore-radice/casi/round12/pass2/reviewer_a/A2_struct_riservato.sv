module A2_struct_riservato(input clk, input [3:0] op, input [7:0] d, input sel, output logic [15:0] y, output logic [3:0] o);
  typedef struct packed { logic [2:0] rsv; logic par; logic [3:0] op; logic [7:0] data; } pkt_t;   // rsv non lo scrive nessuno
  pkt_t p;
  always_comb begin p.op = op; p.data = d; p.par = 0; y = p; p.par = ^{op, d}; if (sel) y = p; o = {p.par, p.op[2:0]}; end
endmodule
