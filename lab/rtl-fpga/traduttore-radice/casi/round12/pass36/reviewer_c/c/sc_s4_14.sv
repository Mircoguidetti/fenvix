// memory with byte enables, two ports, registered output, two banks
module sram #(parameter int AW = 10, DW = 256)(input logic clk, input logic ce, we, input logic [AW-1:0] a, input logic [DW/8-1:0] be, input logic [DW-1:0] d, input logic re, input logic [AW-1:0] ra, output logic [DW-1:0] q);
  logic [DW-1:0] mem [2**AW];
  always_ff @(posedge clk) if (ce && we) for (int i = 0; i < DW/8; i++) if (be[i]) mem[a][8*i +: 8] <= d[8*i +: 8];
  always_ff @(posedge clk) if (re) q <= mem[ra];
endmodule
module s4 #(parameter int AW = 14, DW = 256)(input logic clk, rst_n, input logic swap, input logic ce, we, input logic [AW-1:0] a, input logic [DW/8-1:0] be, input logic [DW-1:0] d, input logic re, input logic [AW-1:0] ra, output logic [DW-1:0] q);
  logic bank, bank_q; logic [DW-1:0] qb [2];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {bank, bank_q} <= '0; else begin if (swap) bank <= ~bank; bank_q <= bank; end
  for (genvar b = 0; b < 2; b++) begin : gb
    sram #(.AW(AW), .DW(DW)) u(.clk, .ce(ce && bank == b), .we, .a, .be, .d, .re(re && bank != b), .ra, .q(qb[b]));
  end
  assign q = bank_q ? qb[0] : qb[1];
endmodule
