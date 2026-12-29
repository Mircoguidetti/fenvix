module cg(input logic clk_i, en_i, test_en_i, output logic clk_o); logic clk_en; always_latch if (clk_i == 1'b0) clk_en <= en_i | test_en_i; assign clk_o = clk_i & clk_en; endmodule
module latrf #(parameter AW=3, DW=16)(input logic clk, rst_n, test_en_i, input logic re, input logic [AW-1:0] ra, output logic [DW-1:0] rd, input logic we, input logic [AW-1:0] wa, input logic [DW-1:0] wd, input logic [DW/8-1:0] be);
  localparam NW = 2**AW; localparam NB = DW/8; logic [AW-1:0] raq; logic [NW-1:0] wsel; logic [NW-1:0][NB-1:0] ck; logic [DW-1:0] mem [NW]; logic [DW-1:0] wdq; logic clk_int;
  cg cw(.clk_i(clk),.en_i(we),.test_en_i(test_en_i),.clk_o(clk_int));
  for (genvar i=0;i<NW;i++) begin : cga assign wsel[i] = we && wa==i; for (genvar j=0;j<NB;j++) begin : b cg c(.clk_i(clk_int),.en_i(wsel[i] & be[j]),.test_en_i(test_en_i),.clk_o(ck[i][j])); end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) raq <= 0; else if (re) raq <= ra; always_ff @(posedge clk or negedge rst_n) if (!rst_n) wdq <= 0; else if (we) wdq <= wd;
  for (genvar i=0;i<NW;i++) begin : lw for (genvar j=0;j<NB;j++) begin : lb always_latch if (ck[i][j]) mem[i][j*8+:8] <= wdq[j*8+:8]; end end
  assign rd = mem[raq];
endmodule
