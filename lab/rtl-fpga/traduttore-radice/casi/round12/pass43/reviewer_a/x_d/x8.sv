module x8(input clk, rst, input [7:0] opa, input [2:0] op, input [7:0] opb, output logic [7:0] y, output logic z); typedef enum logic [2:0] {ADD, SUB, AND_, OR_, SLT, SLL, SRA, MIN} op_e; op_e o; assign o = op_e'(op); logic [7:0] r;
 always_comb unique case (o) ADD: r = opa+opb; SUB: r = opa-opb; AND_: r=opa&opb; OR_: r=opa|opb; SLT: r = 8'($signed(opa)<$signed(opb)); SLL: r = opa << opb[2:0]; SRA: r = $signed(opa) >>> opb[2:0]; MIN: r = $signed(opa)<$signed(opb)?opa:opb; endcase
 always_ff @(posedge clk) if (rst) y<=0; else y<=r; assign z = y==0; endmodule
