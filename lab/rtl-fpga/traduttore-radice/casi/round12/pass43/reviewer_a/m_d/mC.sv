module mC(input clk, rst, input [2:0] we, input [2:0][2:0] wa, input [2:0][15:0] wd, input [2:0] ra, output [15:0] rd, output logic [2:0] last);
 logic [7:0][15:0] m; logic [2:0] l;
 for (genvar p=0;p<3;p++) begin: g
  logic [15:0] h; always_ff @(posedge clk) h <= wd[p];
  always_ff @(posedge clk) begin if (we[p]) m[wa[p]] <= h; if (we[p]) l <= 3'(p); end
 end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 assign rd = m[ra]; assign last = l;
endmodule
